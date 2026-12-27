// SPDX-License-Identifier: Apache-2.0

// Spec memo: docs/spec/SwiftUI/Transitions.md, "Transitions on the target".

import CoreGraphics
import Foundation
internal import NashiRuntime

@frozen public struct AnyTransition {
    /// One change a transition makes to a view that is away, and undoes as the view comes.
    @usableFromInline internal enum Effect {
        case opacity
        case move(Edge)
        case scale(CGFloat, UnitPoint)
    }
    /// The effects of each direction, the inner ones first.
    @usableFromInline internal let insertion: [Effect]
    @usableFromInline internal let removal: [Effect]

    internal init(insertion: [Effect], removal: [Effect]) {
        self.insertion = insertion
        self.removal = removal
    }
    private init(_ effects: [Effect]) { self.init(insertion: effects, removal: effects) }

    public nonisolated(unsafe) static let opacity = AnyTransition([.opacity])

    public static var slide: AnyTransition { asymmetric(insertion: move(edge: .leading), removal: move(edge: .trailing)) }

    public static var scale: AnyTransition { scale(scale: 0) }

    public static func scale(scale: CGFloat, anchor: UnitPoint = .center) -> AnyTransition {
        guard scale.isFinite, anchor.x.isFinite, anchor.y.isFinite else {
            nashiUnimplemented("AnyTransition.scale(scale:anchor:) with a value that is not finite")
        }
        return AnyTransition([.scale(scale, anchor)])
    }

    public static func move(edge: Edge) -> AnyTransition { AnyTransition([.move(edge)]) }

    public static func push(from edge: Edge) -> AnyTransition {
        let opposite: Edge
        switch edge {
        case .top: opposite = .bottom
        case .bottom: opposite = .top
        case .leading: opposite = .trailing
        case .trailing: opposite = .leading
        }
        return AnyTransition(insertion: [.move(edge), .opacity], removal: [.move(opposite), .opacity])
    }

    public static func asymmetric(insertion: AnyTransition, removal: AnyTransition) -> AnyTransition {
        AnyTransition(insertion: insertion.insertion, removal: removal.removal)
    }

    public func combined(with other: AnyTransition) -> AnyTransition {
        AnyTransition(insertion: insertion + other.insertion, removal: removal + other.removal)
    }
}

@available(*, unavailable)
extension AnyTransition: Sendable {}

public extension View {
    nonisolated func transition(_ t: AnyTransition) -> some View {
        TransitionView(content: self, transition: t)
    }
}

internal nonisolated struct TransitionView<Content: View>: View, LayoutView {
    let content: Content
    let transition: AnyTransition
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var layout = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        // The transition nearest to the view counts.
        layout.transition = layout.transition ?? transition
        layout.members = layout.members?.map { member in
            var member = member
            member.transition = member.transition ?? transition
            return member
        }
        return layout
    }
}

/// The containers whose children come and go.
internal protocol TransitioningContainer {}
extension Optional: TransitioningContainer {}
extension AnyView: TransitioningContainer {}
extension ForEach: TransitioningContainer {}
extension IdentityView: TransitioningContainer {}

/// The views a transition of one inside them does not reach past: each lays out views of its own.
internal protocol TransitionBarrier {}
extension VStack: TransitionBarrier {}
extension HStack: TransitionBarrier {}
extension ZStack: TransitionBarrier {}

/// An effect on what is drawn, as of a modifier around it, that can be put around another drawing.
internal typealias DrawEffect = @MainActor (@MainActor () -> Preferences) -> Preferences

/// The last drawing of a view: all a leaving one shows, with what was around it then.
private struct Drawing {
    let layout: ViewLayout
    let rect: CGRect
    let proposal: CGSize
    let effects: [DrawEffect]
    let offset: CGPoint
    let pass: Int
}

/// One view of a container as it comes, stays or goes.
@MainActor private final class TransitionMember {
    var entering: Bool
    var leaving = false
    /// Where the animated values of the effects are kept, and for which effects.
    private var values: ViewNode?
    private var slotNames: [Int] = []
    var drawn: Drawing?
    /// The animation of the change that removed the view: it is drawn where that one is not in force.
    var removal: Animation?

    init(entering: Bool) { self.entering = entering }

    private struct Slot {
        let insertion: AnyTransition.Effect?
        let removal: AnyTransition.Effect?
    }

    private static func kind(_ effect: AnyTransition.Effect) -> Int {
        switch effect {
        case .opacity: return 0
        case .move: return 1
        case .scale: return 2
        }
    }

    private func costPart(for transition: AnyTransition) -> NashiCostPart {
        var part = NashiCostPart.passOpacity
        for effect in leaving ? transition.removal : transition.insertion {
            switch effect {
            case .move: return .passOffset
            case .scale: part = .passScale
            case .opacity: break
            }
        }
        return part
    }

    /// Directions that make the same kinds of change share their values, so that one that turns goes
    /// on from where the other is. Otherwise each direction has its own.
    private static func slots(_ transition: AnyTransition) -> [Slot] {
        if transition.insertion.map(kind) == transition.removal.map(kind) {
            return zip(transition.insertion, transition.removal).map { Slot(insertion: $0, removal: $1) }
        }
        return transition.insertion.map { Slot(insertion: $0, removal: nil) }
            + transition.removal.map { Slot(insertion: nil, removal: $0) }
    }

    /// The values of the slots with the view of `size` away in one direction, or there.
    private static func values(_ slots: [Slot], removal: Bool?, size: CGSize, rightToLeft: Bool) -> [Double] {
        slots.flatMap { slot -> [Double] in
            let either = slot.insertion ?? slot.removal!
            let away = removal.flatMap { $0 ? slot.removal : slot.insertion }
            switch either {
            case .opacity: return [away == nil ? 1 : 0]
            case .scale:
                if case .scale(let scale, _)? = away { return [Double(scale)] }
                return [1]
            case .move:
                guard case .move(let edge)? = away else { return [0, 0] }
                let across = Double(rightToLeft ? size.width : -size.width)
                switch edge {
                case .leading: return [across, 0]
                case .trailing: return [-across, 0]
                case .top: return [0, -Double(size.height)]
                case .bottom: return [0, Double(size.height)]
                }
            }
        }
    }

    /// Draws `layout` in `rect` with the transition's effects as they are now.
    func draw(_ layout: ViewLayout, in rect: CGRect, proposal: CGSize, engine: ViewEngine, environment: EnvironmentValues) -> Preferences {
        let transition = layout.transition ?? .opacity
        let slots = Self.slots(transition)
        let names = slots.map { Self.kind($0.insertion ?? $0.removal!) }
        if names != slotNames {
            values = nil
            slotNames = names
        }
        let rightToLeft = environment.layoutDirection == .rightToLeft
        func state(_ removal: Bool?) -> [Double] {
            Self.values(slots, removal: removal, size: rect.size, rightToLeft: rightToLeft)
        }
        let node: ViewNode
        if let values {
            node = values
        } else {
            node = ViewNode(engine: engine)
            values = node
            _ = engine.animation.shown(state(entering ? false : nil), of: node, engine: engine)
            entering = false
        }
        let target = state(leaving ? true : nil)
        let animation = leaving ? removal : engine.animation.transaction.animation
        let part = NashiCostParts.enabled ? costPart(for: transition) : .passOther
        let shown = engine.animation.drawing(with: animation) {
            engine.animation.shown(target, of: node, engine: engine, costPart: part)
        }

        // At rest the view is drawn as it is.
        if shown == state(nil) { return layout.render(in: rect, proposal: proposal) }
        var index = 0
        var run: (CGRect) -> Preferences = { layout.render(in: $0, proposal: proposal) }
        for slot in slots {
            let inner = run
            let effect = (leaving ? slot.removal : slot.insertion) ?? slot.insertion ?? slot.removal!
            switch effect {
            case .opacity:
                let opacity = shown[index]
                index += 1
                run = { rect in engine.withOpacity(opacity) { inner(rect) } }
            case .scale(_, let anchor):
                let scale = CGFloat(shown[index])
                index += 1
                run = { rect in
                    let x = rightToLeft ? 1 - anchor.x : anchor.x
                    let point = CGPoint(x: rect.minX + rect.width * x, y: rect.minY + rect.height * anchor.y)
                    // A geometry reader finds the view as large as it is drawn.
                    let drawn = CGRect(x: point.x + (rect.minX - point.x) * scale, y: point.y + (rect.minY - point.y) * scale,
                                       width: rect.width * scale, height: rect.height * scale).standardized
                    return engine.animation.drawing(drawn, as: rect, alignment: .topLeading) {
                        engine.withScale(x: scale, y: scale, anchor: point) { inner(rect) }
                    }
                }
            case .move:
                let distance = CGSize(width: shown[index], height: shown[index + 1])
                // A geometry reader finds the view where the move ends, not where it is drawn.
                let end = CGSize(width: target[index], height: target[index + 1])
                index += 2
                run = { rect in
                    let drawn = rect.offsetBy(dx: distance.width, dy: distance.height)
                    return engine.animation.drawing(rect.offsetBy(dx: end.width, dy: end.height), as: drawn, alignment: .topLeading) {
                        engine.animation.drawing(movedBy: distance) { inner(drawn) }
                    }
                }
            }
        }
        return run(rect)
    }

    /// Whether a leaving view has arrived where it goes.
    var hasLeft: Bool {
        guard leaving, let animated = values?.animated else { return false }
        return !animated.isRunning
    }

    func forget() {
        drawn = nil
        values = nil
    }
}

/// The views of one container, by the key of its child.
@MainActor internal final class ContainerTransitions {
    private var present: [AnyHashable: [Int: TransitionMember]] = [:]
    private var order: [AnyHashable] = []
    private var departing: [(key: AnyHashable, members: [Int: TransitionMember])] = []
    private var mounted = false

    /// The layouts of the container's children, each drawn through its transition, after noting
    /// which of them came and which went.
    func layouts(_ layouts: [ViewLayout], of children: [Child], in node: ViewNode, engine: ViewEngine,
                 environment: EnvironmentValues) -> [ViewLayout] {
        if engine.isRendering { reconcile(children.map(\.key), animation: engine.animation.transaction.animation) }
        for entry in departing {
            // A view on its way out stays mounted: it has not disappeared yet.
            _ = node.child(entry.key)
            if engine.isRendering { depart(entry.key, engine: engine, environment: environment) }
        }
        guard engine.isRendering else { return layouts }
        return zip(children, layouts).map { child, layout in
            wrapped(layout, key: child.key, engine: engine, environment: environment)
        }
    }

    private func reconcile(_ keys: [AnyHashable], animation: Animation?) {
        let animated = animation != nil
        let now = Set(keys)
        for key in order where !now.contains(key) {
            guard let members = present.removeValue(forKey: key) else { continue }
            let drawn = members.filter { $0.value.drawn != nil }
            guard animated, !drawn.isEmpty else { continue }
            for member in drawn.values {
                member.leaving = true
                member.removal = animation
            }
            departing.append((key, drawn))
        }
        for key in keys where present[key] == nil {
            if let index = departing.firstIndex(where: { $0.key == key }) {
                let members = departing.remove(at: index).members
                for member in members.values { member.leaving = false }
                present[key] = members
            } else {
                present[key] = [:]
                if mounted && animated { present[key]![0] = TransitionMember(entering: true) }
            }
        }
        order = keys
        mounted = true
    }

    private func member(_ index: Int, of key: AnyHashable) -> TransitionMember {
        if let member = present[key]?[index] { return member }
        // The views that come with their child's first pass all come as it does.
        let member = TransitionMember(entering: present[key]?[0]?.isNew == true)
        present[key, default: [:]][index] = member
        return member
    }

    private func wrapped(_ layout: ViewLayout, key: AnyHashable, engine: ViewEngine, environment: EnvironmentValues) -> ViewLayout {
        func through(_ layout: ViewLayout, _ index: Int) -> ViewLayout {
            let member = member(index, of: key)
            var result = layout
            result.draw = { rect, proposal in
                guard engine.isRendering, !HiddenLayout.active else {
                    // Content that is now hidden has nothing to show as it leaves.
                    if engine.isRendering && member.drawn?.pass != engine.animation.pass { member.drawn = nil }
                    return layout.render(in: rect, proposal: proposal)
                }
                member.drawn = Drawing(layout: layout, rect: rect, proposal: proposal, effects: engine.drawEffects,
                                       offset: engine.animation.offset, pass: engine.animation.pass)
                return member.draw(layout, in: rect, proposal: proposal, engine: engine, environment: environment)
            }
            // `draw` ran the layout's own `finish`.
            result.finish = { $0 }
            return result
        }
        guard let members = layout.members else { return layout.count == 0 ? layout : through(layout, 0) }
        var result = members.count == 1 ? through(layout, 0) : layout
        result.members = members.enumerated().map { through($0.element, $0.offset) }
        return result
    }

    private func depart(_ key: AnyHashable, engine: ViewEngine, environment: EnvironmentValues) {
        engine.departures.append { [weak self, weak engine] in
            guard let self, let engine, let index = self.departing.firstIndex(where: { $0.key == key }) else { return }
            let members = self.departing[index].members.sorted { $0.key < $1.key }.map(\.value)
            let taps = engine.tapRegions.count, drags = engine.dragRegions.count, searches = engine.searchInputRegions.count
            // What a view that is leaving says to those around it is heard no more, nor can it be touched.
            _ = engine.measureUnpresentedScreen {
                for member in members {
                    guard let drawn = member.drawn else { continue }
                    _ = engine.replaying(drawn.effects, movedBy: drawn.offset) {
                        member.draw(drawn.layout, in: drawn.rect, proposal: drawn.proposal, engine: engine, environment: environment)
                    }
                }
                return [:]
            }
            engine.tapRegions.removeSubrange(taps...)
            engine.dragRegions.removeSubrange(drags...)
            engine.searchInputRegions.removeSubrange(searches...)
            if members.allSatisfy({ $0.drawn == nil || $0.hasLeft }) {
                self.departing.remove(at: index)
                // The next pass retires it.
                engine.invalidate()
            }
        }
    }

    /// Drops what refers back to the tree that holds these views.
    func forget() {
        for members in present.values { for member in members.values { member.forget() } }
        departing = []
    }
}

private extension TransitionMember {
    var isNew: Bool { entering && drawn == nil }
}

extension ViewEngine {
    /// The children of a container, with their transitions.
    func transitioned(_ layouts: [ViewLayout], of children: [Child], in node: ViewNode, container: any ContainerView,
                      environment: EnvironmentValues) -> [ViewLayout] {
        // A list moves its rows in its own way.
        guard container is any TransitioningContainer, !isBuildingList, !isDiscoveringListRows else { return layouts }
        let transitions = node.transitions ?? ContainerTransitions()
        node.transitions = transitions
        return transitions.layouts(layouts, of: children, in: node, engine: self, environment: environment)
    }

    /// Draws under an effect that a view leaving from inside it keeps.
    func noting(_ effect: @escaping DrawEffect, _ draw: () -> Preferences) -> Preferences {
        drawEffects.append(effect)
        defer { drawEffects.removeLast() }
        return draw()
    }

    /// Draws a leaving view under the effects and offsets that stood between it and what draws it now.
    func replaying(_ effects: [DrawEffect], movedBy offset: CGPoint, _ draw: @escaping @MainActor () -> Preferences) -> Preferences {
        var run = draw
        for effect in effects.dropFirst(drawEffects.count).reversed() {
            let inner = run
            run = { effect(inner) }
        }
        let distance = CGSize(width: offset.x - animation.offset.x, height: offset.y - animation.offset.y)
        return animation.drawing(movedBy: distance, run)
    }

    /// The transition of a view is its own, or that of the single view it is around.
    func noteTransition(of view: any View, node: ViewNode, in layout: inout ViewLayout) {
        if view is any TransitionBarrier { layout.transition = nil }
        else if layout.transition == nil, node.visited.count == 1 { layout.transition = node.children[node.visited.first!]?.transition }
        node.transition = layout.transition
    }

    /// Builds content, and takes over the drawing of the views leaving from inside it.
    func takingDepartures<Built>(_ build: () -> Built) -> (Built, draw: @MainActor () -> Void) {
        let position = departures.count
        let built = build()
        let own = Array(departures[position...])
        departures.removeSubrange(position...)
        return (built, { for departure in own { departure() } })
    }

    /// Builds a layout that draws the views leaving from inside it beneath what stays.
    func drawingDepartures(_ build: () -> ViewLayout) -> ViewLayout {
        var (layout, leaving) = takingDepartures(build)
        let draw = layout.draw
        layout.draw = { rect, proposal in
            leaving()
            return draw(rect, proposal)
        }
        return layout
    }

    /// Builds the content of an overlay or background, and takes over the views leaving from inside it.
    func buildingLayeredContent(_ build: () -> ViewLayout) -> (ViewLayout, ContentDepartures) {
        let (content, draw) = takingDepartures(build)
        // Content left with nothing to draw leaves what departs from it to whatever is around.
        let carrier = (content.members ?? [content]).firstIndex { $0.count > 0 }
        if carrier == nil { departures.append(draw) }
        return (content, ContentDepartures(engine: self, carrier: carrier, draw: draw))
    }

    /// Draws the leaving views no layout of their own has taken.
    func drawRemainingDepartures() {
        let remaining = departures
        departures = []
        for departure in remaining { departure() }
    }

    func forgetTransitions() {
        func forget(_ node: ViewNode) {
            node.transitions?.forget()
            for child in node.children.values { forget(child) }
        }
        forget(root)
    }
}

/// The views leaving from inside the content of an overlay or background.
struct ContentDepartures {
    fileprivate let engine: ViewEngine
    fileprivate let carrier: Int?
    fileprivate let draw: @MainActor () -> Void

    /// A member of the content; the one that carries the leaving views draws them just beneath itself.
    @MainActor func carried(by member: ViewLayout, at index: Int) -> ViewLayout {
        guard index == carrier else { return member }
        var carrying = member
        carrying.draw = { rect, proposal in
            draw()
            return member.draw(rect, proposal)
        }
        return carrying
    }

    /// Builds a layer, which draws what leaves from inside it unless it is around nothing and may never be drawn.
    @MainActor func layer(_ build: () -> ViewLayout) -> ViewLayout {
        carrier == nil ? build() : engine.drawingDepartures(build)
    }
}
