// SPDX-License-Identifier: Apache-2.0

// How a mounted view's values follow their changes over time: docs/spec/SwiftUI/Animations.md,
// "The animations of a mounted view".

import Foundation
import UIKit
import CoreGraphics
internal import NashiRuntime

private let framesPerSecond = 60.0

/// The transaction of the main thread and the engines with changes that are not yet drawn.
internal enum CurrentTransaction {
    nonisolated(unsafe) static var value = Transaction()
    @MainActor private static var changed: [WeakEngine] = []

    private struct WeakEngine { weak var engine: ViewEngine? }

    @MainActor static func watch(_ engine: ViewEngine) {
        if !changed.contains(where: { $0.engine === engine }) { changed.append(WeakEngine(engine: engine)) }
    }

    static func same(_ first: Transaction, _ second: Transaction) -> Bool {
        first.animation == second.animation && first.disablesAnimations == second.disablesAnimations
    }

    /// Called before a state or an observed value is written: what waits to be drawn in another transaction is drawn first,
    /// so that the write does not join it.
    static func willWrite() {
        if Thread.isMainThread { flush(before: value) }
    }

    /// Draws the changes that were not made in `transaction`, before others are made in it.
    static func flush(before transaction: Transaction) {
        MainActor.assumeIsolated {
            let engines = changed
            changed = []
            for case let engine? in engines.map(\.engine) {
                if engine.changePending && !engine.isRendering && !same(engine.animation.pending, transaction) {
                    engine.host?.window?.layoutIfNeeded()
                }
                // One that could not draw now, as during its own pass, is drawn by a later one.
                if engine.changePending { watch(engine) }
            }
        }
    }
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
    var isRunning: Bool { !running.isEmpty }

    init(_ model: [Double]) { self.model = AnimatableVector(components: model) }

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

/// The frames of one hosted view tree. Its clock counts the frames it has been given while something
/// moves; it never reads the time.
@MainActor internal final class AnimationDriver {
    /// The transaction of the pass under way, or of the part of it being drawn.
    private(set) var transaction = Transaction()
    var pending = Transaction()
    private(set) var pass = 0
    private var frame = 0
    private var moving = false
    private var timer: Timer?
    private var frameRects: [(model: CGRect, shown: CGRect)] = []
    /// How far the offsets around what is being drawn have moved it.
    private(set) var offset = CGPoint.zero

    func beginPass(followsChange: Bool) {
        pass += 1
        moving = false
        transaction = followsChange ? pending : Transaction()
        pending = Transaction()
    }

    func endPass(of engine: ViewEngine) {
        guard moving, timer == nil else { return }
        let timer = Timer(timeInterval: 1 / framesPerSecond, repeats: true) { [weak self, weak engine] timer in
            if !MainActor.assumeIsolated({ self?.tick(engine) ?? false }) { timer.invalidate() }
        }
        self.timer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    /// Draws the next frame. False if nothing moves or nothing shows it, which ends the frames.
    private func tick(_ engine: ViewEngine?) -> Bool {
        guard moving, let host = engine?.host, let window = host.window, !window.isHidden else {
            timer = nil
            return false
        }
        frame += 1
        host.setNeedsLayout()
        window.layoutIfNeeded()
        return true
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

    func shown(_ target: [Double], of node: ViewNode, engine: ViewEngine) -> [Double] {
        // A measurement or a hidden drawing is no frame of the view.
        guard engine.isRendering, !HiddenLayout.active else { return target }
        guard let value = node.animated else {
            node.animated = AnimatedValue(target)
            return target
        }
        let result = value.shown(target, animation: transaction.animation, frame: frame)
        if value.isRunning { moving = true }
        return result
    }

    /// Draws with what is laid out in `model` shown in `shown`.
    func drawing<T>(_ model: CGRect, as shown: CGRect, _ draw: () -> T) -> T {
        frameRects.append((model, shown))
        defer { frameRects.removeLast() }
        return draw()
    }

    /// The rect of the layout that is shown in `rect`: a geometry reader sees the model, not the frame.
    func modelRect(_ rect: CGRect) -> CGRect {
        frameRects.reversed().reduce(rect) { rect, frame in Self.map(rect, from: frame.shown, to: frame.model) }
    }

    static func map(_ rect: CGRect, from: CGRect, to: CGRect) -> CGRect {
        guard from != to, from.width != 0, from.height != 0 else { return rect }
        let x = to.width / from.width, y = to.height / from.height
        return CGRect(x: to.minX + (rect.minX - from.minX) * x, y: to.minY + (rect.minY - from.minY) * y,
                      width: rect.width * x, height: rect.height * y)
    }
}

extension ViewEngine {
    /// Takes note of a change of state or of an observed value in the current transaction.
    func noteChange() {
        let current = CurrentTransaction.value
        if !changePending || current.animation != nil || current.disablesAnimations { animation.pending = current }
        changePending = true
        CurrentTransaction.watch(self)
    }

    /// The color as shown: a change of color goes through the Oklab space, which reproduces the
    /// recorded colors, with the opacity beside it.
    func animatedColor(_ color: UIColor, of node: ViewNode) -> UIColor {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return color }
        let model = Oklab.components(red: Double(red), green: Double(green), blue: Double(blue)) + [Double(alpha)]
        let shown = animation.shown(model, of: node, engine: self)
        guard shown != model else { return color }
        let rgb = Oklab.color(shown)
        return UIColor(red: CGFloat(rgb[0]), green: CGFloat(rgb[1]), blue: CGFloat(rgb[2]), alpha: CGFloat(min(1, max(0, shown[3]))))
    }

    func animatedPaint(_ paint: ShapePaint, of node: ViewNode) -> ShapePaint {
        guard let color = paint.color else { return paint }
        return ShapePaint(operation: paint.operation, color: animatedColor(color, of: node))
    }

    /// Draws a frame modifier laid out in `rect`; `draw` maps the rects of its content to the shown frame.
    func drawFrame(_ rect: CGRect, of node: ViewNode?, _ draw: ((CGRect) -> CGRect) -> Preferences) -> Preferences {
        guard let node else { return draw { $0 } }
        // An offset moves the rect and animates that itself.
        let moved = animation.offset
        let values = animation.shown([rect.minX - moved.x, rect.minY - moved.y, rect.width, rect.height].map(Double.init), of: node, engine: self)
        let shown = CGRect(x: values[0] + moved.x, y: values[1] + moved.y, width: values[2], height: values[3])
        guard shown != rect else { return draw { $0 } }
        return animation.drawing(rect, as: shown) { draw { AnimationDriver.map($0, from: rect, to: shown) } }
    }

    /// Scales what `draw` shows about `anchor`, a point of the window.
    func withScale(x: CGFloat, y: CGFloat, anchor: CGPoint, _ draw: () -> Preferences) -> Preferences {
        guard x != 1 || y != 1, let host, !HiddenLayout.active else { return draw() }
        guard x >= 0, y >= 0, x.isFinite, y.isFinite else { nashiUnimplemented("View.scaleEffect with a negative or unbounded scale") }
        let destination = drawingView ?? host
        let layerStart = colorLayers.count, tapStart = tapRegions.count
        let controls = host.subviews.map(ObjectIdentifier.init)
        let preferences = draw()
        guard controls == host.subviews.map(ObjectIdentifier.init) else { nashiUnimplemented("View.scaleEffect of a control") }
        func scaled(_ rect: CGRect, about point: CGPoint) -> CGRect {
            CGRect(x: point.x + (rect.minX - point.x) * x, y: point.y + (rect.minY - point.y) * y,
                   width: rect.width * x, height: rect.height * y)
        }
        let local = destination.convert(anchor, from: host.window)
        for layer in colorLayers.dropFirst(layerStart) {
            guard layer.superlayer === destination.layer else { nashiUnimplemented("View.scaleEffect of this content") }
            layer.frame = scaled(layer.frame, about: local)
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
private enum Oklab {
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
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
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

internal nonisolated struct ScaleEffectView<Content: View>: View, LayoutView {
    let content: Content
    let x: CGFloat
    let y: CGFloat
    let anchor: UnitPoint
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        func wrap(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            result.members = layout.members?.map(wrap)
            result.draw = { rect, proposal in
                let shown = engine.animation.shown([x, y, anchor.x, anchor.y].map(Double.init), of: node, engine: engine)
                let unitX = environment.layoutDirection == .rightToLeft ? 1 - shown[2] : shown[2]
                let point = CGPoint(x: rect.minX + rect.width * unitX, y: rect.minY + rect.height * shown[3])
                return engine.withScale(x: shown[0], y: shown[1], anchor: point) { layout.draw(rect, proposal) }
            }
            return result
        }
        return wrap(child)
    }
}
