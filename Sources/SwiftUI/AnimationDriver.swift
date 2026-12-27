// SPDX-License-Identifier: Apache-2.0

// How a mounted view's values follow their changes over time: docs/spec/SwiftUI/Animations.md,
// "The animations of a mounted view".

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
internal import NashiRuntime

private let framesPerSecond = 60.0

/// The transaction of the main thread.
internal enum CurrentTransaction {
    nonisolated(unsafe) static var value = Transaction()
}

/// The changes a view tree has yet to draw, grouped by the transaction they were made in, in the order
/// made. Each group is drawn by a pass of its own, with the states of the later groups put back to what
/// they were for the length of its drawing, so that no write draws and no drawing runs inside a write.
@MainActor internal final class WriteJournal {
    /// A state written in a group: `exchange` swaps its value with the one held here.
    private struct Write {
        let storage: ObjectIdentifier
        let exchange: () -> Void
    }
    private struct Group {
        var transaction: Transaction
        var writes: [Write] = []
        /// Whether a change came from elsewhere than a state, whose value cannot be put back.
        var external = false
        /// Whether it holds results that bring a transaction of their own.
        var results = false
    }
    private var groups: [Group] = []
    private var later: [Write] = []
    private var exchanging = false
    // Groups past this many, as of a tree that never draws, join the last one.
    private static let groupLimit = 16

    private static func same(_ first: Transaction, _ second: Transaction) -> Bool {
        first.animation == second.animation && first.disablesAnimations == second.disablesAnimations
    }

    /// Makes the last group the one of the current transaction. True if it was not.
    private func open() -> Bool {
        let current = CurrentTransaction.value
        if let last = groups.last, Self.same(last.transaction, current) { return false }
        if groups.count == Self.groupLimit { groups[groups.count - 1].transaction = current }
        else { groups.append(Group(transaction: current)) }
        return true
    }

    func wrote(_ storage: ObjectIdentifier, exchange: @escaping () -> Void) {
        guard !exchanging else { return }
        _ = open()
        guard !groups[groups.count - 1].writes.contains(where: { $0.storage == storage }) else { return }
        groups[groups.count - 1].writes.append(Write(storage: storage, exchange: exchange))
    }

    /// A change a view has been told of. That of a state has opened its group already.
    func changed() {
        guard !exchanging else { return }
        // Results with a transaction of their own are told again without one, by the models that
        // changed and by other observers of them: that is the same change.
        if let last = groups.last, last.results, last.writes.isEmpty, Self.same(CurrentTransaction.value, Transaction()) { return }
        if open() { groups[groups.count - 1].external = true }
    }

    /// A change that results told of with their own transaction, the current one. What the same turn
    /// has told of in none is drawn with it.
    func changedResults() {
        guard !exchanging else { return }
        if let last = groups.last, last.external, last.writes.isEmpty, Self.same(last.transaction, Transaction()) {
            groups[groups.count - 1].transaction = CurrentTransaction.value
        }
        changed()
        groups[groups.count - 1].results = true
    }

    /// The transaction of the next pass, with the states of the groups after it put back.
    func begin() -> Transaction {
        guard !groups.isEmpty else { return Transaction() }
        // What cannot be put back is drawn before the states that were written apart from it.
        if let index = groups.indices.dropFirst().first(where: { groups[$0].external }) {
            let earlier = Set(groups[..<index].flatMap { $0.writes.map(\.storage) })
            if !groups[index].writes.contains(where: { earlier.contains($0.storage) }) {
                groups.insert(groups.remove(at: index), at: 0)
            }
        }
        let group = groups.removeFirst()
        later = groups.flatMap(\.writes)
        exchange(later.reversed())
        return group.transaction
    }

    /// Gives the states of the later groups their values again.
    func end() {
        exchange(later)
        later = []
    }

    func discard() { groups = [] }

    private func exchange(_ writes: [Write]) {
        exchanging = true
        defer { exchanging = false }
        for write in writes { write.exchange() }
    }
}

/// The clock of animations: a count of frames, 60 to the second, that every view tree reads. A timer
/// advances it while something moves, by as many frames as its schedule has passed, unless it is held;
/// a held clock moves only when advanced, frame by frame.
@MainActor internal enum AnimationClock {
    private(set) static var frame = 0
    private static var held = false
    private static var timer: Timer?
    private static var scheduled = Date(timeIntervalSinceReferenceDate: 0)
    private struct Watched { weak var engine: ViewEngine? }
    private static var watched: [Watched] = []
    private struct DueInput { weak var node: ViewNode? }
    private static var dueInputs: [DueInput] = []
    private static var drawingTick = false

    static func watch(_ engine: ViewEngine) {
        if !watched.contains(where: { $0.engine === engine }) { watched.append(Watched(engine: engine)) }
        run()
    }

    static func hold(_ hold: Bool) {
        held = hold
        if held {
            timer?.invalidate()
            timer = nil
            deliverDueInputs()
        } else {
            run()
        }
    }

    // The timeline timer can arrive first when both timers are due at the same Date.
    static func joinDueFrame(_ node: ViewNode, at date: Date) -> Bool {
        guard !drawingTick, let timer, timer.fireDate <= date,
              let engine = node.engine, engine.animation.moving,
              let window = engine.host?.window, !window.isHidden,
              watched.contains(where: { $0.engine === engine }) else { return false }
        engine.noteChange()
        node.dirty = true
        dueInputs.append(DueInput(node: node))
        return true
    }

    private static func deliverDueInputs() {
        let inputs = dueInputs
        dueInputs.removeAll(keepingCapacity: true)
        for input in inputs {
            if let node = input.node, node.dirty { node.engine?.invalidate() }
        }
    }

    static func advance(frames: Int) {
        for _ in 0..<frames {
            frame += 1
            draw()
        }
    }

    private static func run() {
        guard !held, timer == nil, !watched.isEmpty else { return }
        let timer = Timer(timeInterval: 1 / framesPerSecond, repeats: true) { timer in
            let date = timer.fireDate
            if !MainActor.assumeIsolated({ tick(next: date) }) { timer.invalidate() }
        }
        self.timer = timer
        scheduled = timer.fireDate
        RunLoop.main.add(timer, forMode: .common)
    }

    /// False if nothing moves any more, which ends the timer.
    private static func tick(next: Date) -> Bool {
        // A repeating timer's next date is the first point of its schedule still to come.
        frame += max(1, Int((next.timeIntervalSince(scheduled) * framesPerSecond).rounded()))
        scheduled = next
        drawingTick = true
        defer { drawingTick = false }
        deliverDueInputs()
        draw(at: Date())
        if watched.isEmpty { timer = nil }
        return !watched.isEmpty
    }

    private static func draw(at date: Date? = nil) {
        watched = watched.filter {
            guard let engine = $0.engine, engine.animation.moving, let window = engine.host?.window else { return false }
            return !window.isHidden
        }
        for case let engine? in watched.map(\.engine) {
            let cost = NashiCostParts.begin(.animationSteps)
            defer { NashiCostParts.end(cost) }
            if engine.drawFadingFrame() || engine.drawSolidColorFrame() { continue }
            engine.animation.drawingClockFrame(at: date) {
                engine.host?.setNeedsLayout()
                engine.host?.window?.layoutIfNeeded()
            }
        }
    }
}

// What a host or a test that drives the time of the target calls.
@_silgen_name("_NashiHoldAnimationClock")
@usableFromInline @MainActor internal func nashiHoldAnimationClock(_ held: Bool) { AnimationClock.hold(held) }

@_silgen_name("_NashiAdvanceAnimationClock")
@usableFromInline @MainActor internal func nashiAdvanceAnimationClock(_ seconds: TimeInterval) {
    precondition(seconds >= 0 && seconds <= 3600, "the animation clock advances by 0 to 3600 seconds")
    AnimationClock.advance(frames: Int((seconds * framesPerSecond).rounded()))
}

/// The values of a view as one vector. A missing component is zero.
internal struct AnimatableVector: VectorArithmetic {
    var components: [Double]
    static var zero: AnimatableVector { AnimatableVector(components: []) }
    private static func combine(_ a: Self, _ b: Self, _ operation: (Double, Double) -> Double) -> Self {
        AnimatableVector(components: (0..<max(a.components.count, b.components.count)).map {
            operation($0 < a.components.count ? a.components[$0] : 0, $0 < b.components.count ? b.components[$0] : 0)
        })
    }
    static func + (lhs: Self, rhs: Self) -> Self { combine(lhs, rhs, +) }
    static func - (lhs: Self, rhs: Self) -> Self { combine(lhs, rhs, -) }
    mutating func scale(by rhs: Double) { components = components.map { $0 * rhs } }
    var magnitudeSquared: Double { components.reduce(0) { $0 + $1 * $1 } }
}

/// One value of a view, the model, and the animations still on their way to it.
@MainActor internal final class AnimatedValue {
    private struct Running {
        let animation: Animation
        // The sum of the changes up to and with this animation's, from where the first one began.
        var total: AnimatableVector
        var start: Int
        var state = AnimationState<AnimatableVector>()
    }
    private var model: AnimatableVector
    private var running: [Running] = []
    /// The pass that last drew the value.
    var pass = 0
    var isRunning: Bool { !running.isEmpty }

    init(_ model: [Double]) { self.model = AnimatableVector(components: model) }

    /// Takes the components of `target` that are not `own` as they are, with no animation toward them.
    func adopt(_ target: [Double], except own: [Bool]) {
        for index in target.indices where !own[index] { model.components[index] = target[index] }
    }

    func shows(_ target: [Double]) -> Bool { model == AnimatableVector(components: target) }

    /// What is shown at `frame` of a value that is now `target`.
    func shown(_ target: [Double], animation: Animation?, frame: Int) -> [Double] {
        let target = AnimatableVector(components: target)
        if target != model {
            let change = target - model
            model = target
            if let animation, change.components.allSatisfy(\.isFinite) { start(animation, change: change, frame: frame) }
        }
        guard !running.isEmpty else { return target.components }
        var output = AnimatableVector.zero
        var finished: Int?
        for index in running.indices {
            let entry = running[index]
            var context = AnimationContext(state: entry.state)
            let value = entry.animation.animate(value: entry.total - output, time: Double(frame - entry.start) / framesPerSecond, context: &context)
            running[index].state = context.state
            if let value {
                output += value
            } else {
                output = entry.total
                finished = index
            }
        }
        if let finished {
            let reached = running[finished].total
            running.removeFirst(finished + 1)
            for index in running.indices { running[index].total = running[index].total - reached }
            output = output - reached
        }
        guard let total = running.last?.total else { return target.components }
        return (target + output - total).components
    }

    private func start(_ animation: Animation, change: AnimatableVector, frame: Int) {
        let total = (running.last?.total ?? .zero) + change
        if let previous = running.last {
            var context = AnimationContext(state: previous.state)
            if animation.merges(previous: previous.animation, value: total, time: Double(frame - previous.start) / framesPerSecond, context: &context) {
                running[running.count - 1] = Running(animation: animation, total: total, start: frame, state: context.state)
                return
            }
        }
        running.append(Running(animation: animation, total: total, start: frame))
    }
}

/// What one hosted view tree draws of the changes of its values.
@MainActor internal final class AnimationDriver {
    /// The transaction of the pass under way, or of the part of it being drawn.
    private(set) var transaction = Transaction()
    let journal = WriteJournal()
    private(set) var pass = 0
    private(set) var moving = false
    private(set) var clockFrameDate: Date?
    private(set) var costPass: NashiCostPart?
    private var movingCostParts: Set<NashiCostPart> = []

    func drawingClockFrame(at date: Date?, _ draw: () -> Void) {
        let previous = clockFrameDate
        let previousCostPass = costPass
        clockFrameDate = date
        if NashiCostParts.enabled {
            costPass = [.passOffset, .passScale, .passOther, .passColor, .passOpacity]
                .first(where: movingCostParts.contains) ?? .passOther
        }
        defer {
            clockFrameDate = previous
            costPass = previousCostPass
        }
        draw()
    }
    /// The values that the last pass or frame left on their way.
    private var movingValues: Set<ObjectIdentifier> = []
    private var frameRects: [(model: CGRect, shown: CGRect, alignment: Alignment)] = []
    /// How far the offsets around what is being drawn have moved it.
    private(set) var offset = CGPoint.zero

    func beginPass(followsChange: Bool) {
        pass += 1
        moving = false
        movingValues = []
        movingCostParts.removeAll()
        if !followsChange { journal.discard() }
        transaction = journal.begin()
    }

    func stillMoving(_ value: AnimatedValue, costPart: NashiCostPart = .passOther) {
        moving = true
        movingValues.insert(ObjectIdentifier(value))
        if NashiCostParts.enabled { movingCostParts.insert(costPart) }
    }

    /// Whether nothing is on its way but some of `values`.
    func isMovingOnly(_ values: [AnimatedValue]) -> Bool {
        movingValues.isSubset(of: values.map(ObjectIdentifier.init))
    }

    func beginFrame() {
        moving = false
        movingValues = []
        movingCostParts.removeAll()
    }

    /// After the drawing and before any action, which sees every state as it is.
    func endPass(of engine: ViewEngine) {
        journal.end()
        if moving { AnimationClock.watch(engine) }
    }

    /// Records a state about to be replaced, for the tree that holds it.
    nonisolated static func willReplace<Value>(_ storage: StateStorage<Value>, _ previous: Value, in node: ViewNode?) {
        guard Thread.isMainThread, let node else { return }
        var held = previous
        let exchange = {
            let now = storage.value
            storage.write(held)
            held = now
        }
        // Made here: an isolated closure may not take the metatype of `Value` with it.
        nonisolated(unsafe) let write = (node, ObjectIdentifier(storage), exchange)
        MainActor.assumeIsolated {
            guard let engine = write.0.engine, engine.host?.window != nil else { return }
            engine.animation.journal.wrote(write.1, exchange: write.2)
        }
    }

    /// Evaluates a body so that a later change of an observed model it reads reaches its view.
    func followingModel<T>(of node: ViewNode, _ body: () -> T) -> T {
        withObservationTracking(body) { [weak node] in node?.inputChanged() }
    }

    func drawing<T>(movedBy distance: CGSize, _ draw: () -> T) -> T {
        let previous = offset
        offset = CGPoint(x: offset.x + distance.width, y: offset.y + distance.height)
        defer { offset = previous }
        return draw()
    }

    func drawing<T>(with animation: Animation?, _ draw: () -> T) -> T {
        let previous = transaction
        transaction.animation = animation
        defer { transaction = previous }
        return draw()
    }

    /// Draws under a modifier's animation, unless the transaction disables animations.
    func drawing<T>(over animation: Animation?, _ draw: () -> T) -> T {
        transaction.disablesAnimations ? draw() : drawing(with: animation, draw)
    }

    /// What is shown of `target`, the value of `node`. A node over several rects, as a frame over
    /// several members, is one value only for the first of a pass: `once` leaves the others as they are.
    func shown(_ target: [Double], of node: ViewNode, engine: ViewEngine, once: Bool = false, costPart: NashiCostPart = .passOther) -> [Double] {
        // A measurement or a hidden drawing is no frame of the view.
        guard engine.isRendering, !HiddenLayout.active else { return target }
        guard let value = node.animated else {
            node.animated = AnimatedValue(target)
            node.animated?.pass = pass
            return target
        }
        if once && value.pass == pass && !value.shows(target) { return target }
        value.pass = pass
        let result = value.shown(target, animation: transaction.animation, frame: AnimationClock.frame)
        if value.isRunning { stillMoving(value, costPart: costPart) }
        // A value on the way, unlike its ends, may be one that nothing can draw.
        return result.allSatisfy(\.isFinite) ? result : target
    }

    /// Draws with what is laid out in `model` shown in `shown`.
    func drawing<T>(_ model: CGRect, as shown: CGRect, alignment: Alignment, _ draw: () -> T) -> T {
        frameRects.append((model, shown, alignment))
        defer { frameRects.removeLast() }
        return draw()
    }

    var isInMovingFrame: Bool { frameRects.contains { $0.model != $0.shown } }

    /// Where a frame laid out in `rect` of a moving one is at another size: aligned as that one aligns
    /// its content, if it is the content, and from the same corner otherwise.
    func replaced(_ rect: CGRect, size: CGSize, environment: EnvironmentValues) -> CGRect {
        if let outer = frameRects.last {
            let found = placed(rect.size, in: outer.shown, alignment: outer.alignment, environment: environment)
            if abs(found.minX - rect.minX) < 0.001 && abs(found.minY - rect.minY) < 0.001 {
                return placed(size, in: outer.shown, alignment: outer.alignment, environment: environment)
            }
        }
        return CGRect(origin: rect.origin, size: size)
    }

    /// The rect of the layout that is shown in `rect`: a geometry reader sees the model, not the frame.
    func modelRect(_ rect: CGRect) -> CGRect {
        frameRects.reversed().reduce(rect) { rect, frame in Self.map(rect, from: frame.shown, to: frame.model) }
    }

    private static func map(_ rect: CGRect, from: CGRect, to: CGRect) -> CGRect {
        guard from != to else { return rect }
        // Along a side of no length there is nothing to take a part of: the whole of the other stands for it.
        func side(_ start: CGFloat, _ length: CGFloat, _ from: (CGFloat, CGFloat), _ to: (CGFloat, CGFloat)) -> (CGFloat, CGFloat) {
            guard from.1 != 0 else { return to }
            return (to.0 + (start - from.0) * to.1 / from.1, length * to.1 / from.1)
        }
        let x = side(rect.minX, rect.width, (from.minX, from.width), (to.minX, to.width))
        let y = side(rect.minY, rect.height, (from.minY, from.height), (to.minY, to.height))
        return CGRect(x: x.0, y: y.0, width: x.1, height: y.1)
    }
}

extension ViewEngine {
    /// Takes note of a change of state or of an observed value in the current transaction.
    func noteChange() {
        if host?.window != nil { animation.journal.changed() }
        changePending = true
    }

    /// The color as shown: a change of color goes through the Oklab space, which reproduces the
    /// recorded colors, with the opacity beside it.
    func animatedColor(_ color: UIColor, of node: ViewNode, solidLayer: CALayer? = nil) -> UIColor {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return color }
        let model = Oklab.components(red: Double(red), green: Double(green), blue: Double(blue)) + [Double(alpha)]
        let shown = animation.shown(model, of: node, engine: self, costPart: .passColor)
        let displayed = SolidColorPart.color(shown, model: model, original: color)
        if let layer = solidLayer, isRendering, let value = node.animated,
           value.pass == animation.pass, value.isRunning {
            solidColorParts.append(SolidColorPart(layer: layer, value: value, model: model,
                                                 original: color, initial: displayed.cgColor))
        }
        return displayed
    }

    func animatedPaint(_ paint: ShapePaint, of node: ViewNode) -> ShapePaint {
        guard let color = paint.color else { return paint }
        return ShapePaint(operation: paint.operation, color: animatedColor(color, of: node))
    }

    /// Draws the content of an offset modifier.
    func drawOffset(_ distance: CGSize, of node: ViewNode, in rect: CGRect, environment: EnvironmentValues, _ draw: (CGRect) -> Preferences) -> Preferences {
        let values = animation.shown([distance.width, distance.height].map(Double.init), of: node, engine: self, costPart: .passOffset)
        let moved = CGSize(width: environment.layoutDirection == .rightToLeft ? -values[0] : values[0], height: values[1])
        return animation.drawing(movedBy: moved) { draw(rect.offsetBy(dx: moved.width, dy: moved.height)) }
    }

    func animatedOpacity(_ opacity: Double, of node: ViewNode) -> Double {
        animation.shown([opacity], of: node, engine: self, costPart: .passOpacity)[0]
    }

    /// Draws a frame modifier laid out in `rect`. While its rect moves, its content is laid out in the
    /// shown one, so that it follows a frame that grows from or shrinks to nothing.
    func drawFrame(_ child: ViewLayout, _ x: AxisConstraint, _ y: AxisConstraint, _ alignment: Alignment, in rect: CGRect,
                   proposal: CGSize, of node: ViewNode, environment: EnvironmentValues) -> Preferences {
        // An offset moves the rect and animates that itself.
        let moved = animation.offset
        let model = [rect.minX - moved.x, rect.minY - moved.y, rect.width, rect.height].map(Double.init)
        // Inside a moving frame the content is laid out anew in each shown rect, which gives its place.
        // Only a size this frame declares changes by an animation of its own.
        let carried = animation.isInMovingFrame
        let own = [!carried, !carried, !carried || x.fixed != nil, !carried || y.fixed != nil]
        if carried && isRendering && !HiddenLayout.active, let value = node.animated, value.pass != animation.pass {
            value.adopt(model, except: own)
        }
        var values = animation.shown(model, of: node, engine: self, once: true)
        for index in values.indices where !own[index] { values[index] = model[index] }
        // Below zero, where a spring may pass, the origin goes on and the size is the magnitude.
        let size = CGSize(width: abs(values[2]), height: abs(values[3]))
        let shown = values == model ? rect
            : carried ? animation.replaced(rect, size: size, environment: environment)
            : CGRect(origin: CGPoint(x: values[0] + moved.x, y: values[1] + moved.y), size: size)
        let across = shown.width == rect.width ? x : AxisConstraint(fixed: shown.width)
        let down = shown.height == rect.height ? y : AxisConstraint(fixed: shown.height)
        return animation.drawing(rect, as: shown, alignment: alignment) {
            let size = child.size(CGSize(width: across.proposal(shown.width), height: down.proposal(shown.height)))
            return child.render(in: placed(size, in: shown, alignment: alignment, environment: environment),
                                proposal: CGSize(width: across.proposal(proposal.width), height: down.proposal(proposal.height)))
        }
    }

    /// Scales what `draw` shows about `anchor`, a point of the window. A negative scale mirrors it.
    func withScale(x: CGFloat, y: CGFloat, anchor: CGPoint, _ draw: () -> Preferences) -> Preferences {
        guard x != 1 || y != 1, let host, !HiddenLayout.active else { return draw() }
        guard x.isFinite, y.isFinite else { nashiUnimplemented("View.scaleEffect with an unbounded scale") }
        let destination = drawingView ?? host
        let layerStart = colorLayers.count, tapStart = tapRegions.count
        // What is not a layer of this pass stays where it is, so a scale over it is not drawn.
        let placed = [placedViews, dragRegions.count, searchInputRegions.count]
        let views = host.subviews.map(ObjectIdentifier.init), forms = formViews.count
        let preferences = noting({ self.withScale(x: x, y: y, anchor: anchor, $0) }, draw)
        // The groups of effects in the content, a blur's among them, hold layers, which scale with them.
        let added = formViews.dropFirst(forms)
        let groups = added.compactMap { $0 as? EffectGroupView }
            .filter { group in group.subviews.allSatisfy { $0 is EffectGroupView } }
        let outermost = groups.filter { $0.superview === destination }
        guard placed == [placedViews - groups.count, dragRegions.count, searchInputRegions.count],
              views == host.subviews.filter({ view in !outermost.contains { $0 === view } }).map(ObjectIdentifier.init)
        else { nashiUnimplemented("View.scaleEffect of UIKit content") }
        func scaled(_ rect: CGRect, about point: CGPoint) -> CGRect {
            CGRect(x: point.x + (rect.minX - point.x) * x, y: point.y + (rect.minY - point.y) * y,
                   width: rect.width * x, height: rect.height * y).standardized
        }
        let local = destination.convert(anchor, from: host.window)
        let origin = destination.bounds.origin
        for group in outermost {
            let about = CGPoint(x: local.x - origin.x, y: local.y - origin.y)
            group.layer.setAffineTransform(group.layer.affineTransform()
                .concatenating(CGAffineTransform(translationX: -about.x, y: -about.y))
                .concatenating(CGAffineTransform(scaleX: x, y: y))
                .concatenating(CGAffineTransform(translationX: about.x, y: about.y)))
        }
        for layer in colorLayers.dropFirst(layerStart) {
            var above = layer.superlayer
            while let current = above, current !== destination.layer, !outermost.contains(where: { $0.layer === current }) {
                above = current.superlayer
            }
            if let above, above !== destination.layer { continue }
            guard layer.superlayer === destination.layer else { nashiUnimplemented("View.scaleEffect of this content") }
            let transform = layer.transform
            layer.transform = CATransform3DIdentity
            layer.frame = scaled(layer.frame, about: local)
            layer.transform = x < 0 || y < 0 ? CATransform3DScale(transform, x < 0 ? -1 : 1, y < 0 ? -1 : 1, 1) : transform
        }
        for index in tapRegions.indices.dropFirst(tapStart) {
            let region = tapRegions[index]
            guard region.masks.isEmpty else { nashiUnimplemented("View.scaleEffect of a shaped tap area") }
            tapRegions[index] = TapRegion(node: region.node, rect: scaled(region.rect, about: anchor), count: region.count, action: region.action)
        }
        return preferences
    }
}

/// The color space of Björn Ottosson's "A perceptual color space for image processing"
/// (https://bottosson.github.io/posts/oklab/, public domain).
internal enum Oklab {
    static func linear(_ c: Double) -> Double {
        abs(c) <= 0.04045 ? c / 12.92 : copysign(pow((abs(c) + 0.055) / 1.055, 2.4), c)
    }
    static func encoded(_ c: Double) -> Double {
        abs(c) <= 0.0031308 ? 12.92 * c : copysign(1.055 * pow(abs(c), 1 / 2.4) - 0.055, c)
    }
    static func components(red: Double, green: Double, blue: Double) -> [Double] {
        let r = linear(red), g = linear(green), b = linear(blue)
        let l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
        let m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
        let s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
        return [0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
                1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
                0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s]
    }
    static func color(_ lab: [Double]) -> [Double] {
        func cube(_ v: Double) -> Double { v * v * v }
        let l = cube(lab[0] + 0.3963377774 * lab[1] + 0.2158037573 * lab[2])
        let m = cube(lab[0] - 0.1055613458 * lab[1] - 0.0638541728 * lab[2])
        let s = cube(lab[0] - 0.0894841775 * lab[1] - 1.2914855480 * lab[2])
        return [4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
                -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
                -0.0041960863 * l - 0.7034186147 * m + 1.7076127010 * s].map { min(1, max(0, encoded($0))) }
    }
}

internal nonisolated struct ValueAnimationView<Content: View, Value: Equatable>: View, LayoutView {
    let content: Content
    let animation: Animation?
    let value: Value
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    private struct Seen {
        var value: Value
        var changedPass: Int?
    }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var seen = node.updateValue as? Seen
        if engine.isRendering {
            if seen == nil {
                seen = Seen(value: value)
            } else if seen!.value != value {
                seen = Seen(value: value, changedPass: engine.animation.pass)
            }
            node.updateValue = seen
        }
        let changed = seen?.changedPass == engine.animation.pass
        func build() -> ViewLayout { engine.build(content, node: node.child(0), environment: environment, revision: revision) }
        // A view that comes or goes is told of while the content is built.
        let child = changed ? engine.animation.drawing(over: animation, build) : build()
        func wrap(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            result.members = layout.members?.map(wrap)
            result.draw = { rect, proposal in
                guard changed, !engine.animation.transaction.disablesAnimations else { return layout.draw(rect, proposal) }
                return engine.animation.drawing(with: animation) { layout.draw(rect, proposal) }
            }
            return result
        }
        return wrap(child)
    }
}
