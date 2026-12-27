// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
import CoreGraphics
import QuartzCore
internal import NashiRuntime

public struct ContentShapeKinds: OptionSet, Sendable {
    public var rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static var interaction: ContentShapeKinds { ContentShapeKinds(rawValue: 1) }
    public static var dragPreview: ContentShapeKinds { ContentShapeKinds(rawValue: 2) }
    public static var contextMenuPreview: ContentShapeKinds { ContentShapeKinds(rawValue: 4) }
    public static var hoverEffect: ContentShapeKinds { ContentShapeKinds(rawValue: 8) }
    public static var accessibility: ContentShapeKinds { ContentShapeKinds(rawValue: 64) }
}

public extension View {
    nonisolated func clipped(antialiased: Bool = false) -> some View { EffectView(content: self, effect: .clip) }
    nonisolated func clipShape<S>(_ shape: S, style: FillStyle = FillStyle()) -> some View where S : Shape { EffectView(content: self, effect: .clipShape(shape, style)) }
    nonisolated func shadow(color: Color = Color(.sRGBLinear, white: 0, opacity: 0.33), radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0) -> some View { EffectView(content: self, effect: .shadow(color, radius: radius, x: x, y: y)) }
    nonisolated func scaleEffect(_ s: CGFloat, anchor: UnitPoint = .center) -> some View { EffectView(content: self, effect: .scale(x: s, y: s, anchor: anchor)) }
    nonisolated func scaleEffect(_ scale: CGSize, anchor: UnitPoint = .center) -> some View { EffectView(content: self, effect: .scale(x: scale.width, y: scale.height, anchor: anchor)) }
    nonisolated func scaleEffect(x: CGFloat = 1.0, y: CGFloat = 1.0, anchor: UnitPoint = .center) -> some View { EffectView(content: self, effect: .scale(x: x, y: y, anchor: anchor)) }
    nonisolated func rotationEffect(_ angle: Angle, anchor: UnitPoint = .center) -> some View { EffectView(content: self, effect: .rotation(angle, anchor: anchor)) }
    nonisolated func brightness(_ amount: Double) -> some View { EffectView(content: self, effect: .brightness(amount)) }
    nonisolated func saturation(_ amount: Double) -> some View { EffectView(content: self, effect: .saturation(amount)) }
    nonisolated func position(_ position: CGPoint) -> some View { EffectView(content: self, effect: .position(position)) }
    nonisolated func position(x: CGFloat = 0, y: CGFloat = 0) -> some View { position(CGPoint(x: x, y: y)) }
    nonisolated func zIndex(_ value: Double) -> some View { EffectView(content: self, effect: .zIndex(value)) }
    nonisolated func allowsHitTesting(_ enabled: Bool) -> some View { EffectView(content: self, effect: .hitTesting(enabled)) }
    nonisolated func contentShape<S>(_ kind: ContentShapeKinds, _ shape: S, eoFill: Bool = false) -> some View where S : Shape { ContentShapeKindView(content: self, kind: kind, shape: shape, eoFill: eoFill) }
}

/// What the effects on a view tell the containers and gestures around it.
internal struct EffectTraits {
    var zIndex: Double?
    var ignoresHits = false
    /// Whether `area` is where `position` put the view, wherever the rect around it lies.
    var positioned = false
    /// The part of the view's layout rect that a gesture around it covers, once the view is drawn.
    var area: (@MainActor (CGRect) -> CGRect)?
    /// Where a region of the view's layout rect is drawn, as a map of the window.
    var transform: (@MainActor (CGRect) -> CGAffineTransform)?

    @MainActor func drawn(_ region: ViewEngine.TapRegion, in rect: CGRect) -> ViewEngine.TapRegion {
        guard let transform else { return region }
        return region.mapped(by: transform(rect)) ?? region.emptied
    }
}

extension ViewEngine.TapRegion {
    /// The region as drawn under `transform`; nil for one drawn flat.
    func mapped(by transform: CGAffineTransform) -> Self? {
        guard transform.a * transform.d - transform.b * transform.c != 0 else { return nil }
        let inverse = transform.inverted()
        var result = self
        result.toLocal = inverse.concatenating(toLocal)
        for index in result.masks.indices { result.masks[index].toLocal = inverse.concatenating(masks[index].toLocal) }
        return result
    }
    var emptied: Self { Self(node: node, rect: .null, count: count, action: action) }
}

// The views that stand for a modifier around one view, which keeps its place in a stack's order.
internal protocol TraitCarrier {}
extension EffectView: TraitCarrier {}
extension ContentShapeKindView: TraitCarrier {}
extension ContentShapeLayoutView: TraitCarrier {}
extension AppearanceEffectView: TraitCarrier {}
extension LayoutModifierView: TraitCarrier {}
extension LayeredLayoutView: TraitCarrier {}
extension StyleLayoutView: TraitCarrier {}
extension ModifiedContent: TraitCarrier {}
extension _ViewModifier_Content: TraitCarrier {}

/// A padding or a frame, which adds nothing of its own for a touch to meet.
internal protocol EmptySurround {}
extension LayoutModifierView: EmptySurround {}

extension ViewEngine {
    /// The engine whose render is under way.
    static weak var drawing: ViewEngine?

    func carryTraits(of view: any View, node: ViewNode, into layout: inout ViewLayout) {
        if view is any TraitCarrier, let inner = node.children[0]?.effectTraits {
            layout.traits.zIndex = layout.traits.zIndex ?? inner.zIndex
            if view is any EmptySurround {
                layout.traits.ignoresHits = layout.traits.ignoresHits || inner.ignoresHits
                if inner.positioned { (layout.traits.area, layout.traits.positioned) = (inner.area, true) }
            }
        }
        node.effectTraits = layout.traits
    }

    /// The part of the window, in layout coordinates, that can show what is drawn here.
    func visibleBounds(of window: UIWindow) -> CGRect {
        let t = effectTransform
        return t.a * t.d - t.b * t.c == 0 ? window.bounds : window.bounds.applying(t.inverted())
    }

    /// The drawing view, if an effect holds it: a list row under an effect draws into its own view,
    /// and what it puts there has to stay there.
    var viewUnderEffect: UIView? {
        var view = drawingView
        while let current = view, !(current is EffectGroupView) { view = current.superview }
        return view == nil ? nil : drawingView
    }

    /// Draws into a view of its own, which `configure` then clips, transforms or filters. A view leaving
    /// from inside keeps all of that; `transform` is the map `configure` applies, if it applies one.
    func drawGroup(_ api: String, transform: CGAffineTransform = .identity, _ draw: () -> Preferences,
                   configure: @escaping @MainActor (EffectGroupView, UIView) -> Void) -> Preferences {
        guard !HiddenLayout.active, host != nil else { return draw() }
        let kept = keptViews.count
        return drawGroup(api, transform: transform, holding: draw) { group, destination, stayed in
            // A part that puts itself in the hosting view, or stays there as a navigation view does, would
            // be drawn without the effect.
            guard kept == self.keptViews.count, stayed.isEmpty else { nashiUnimplemented(api) }
            configure(group, destination)
        }
    }

    /// `drawGroup`, telling `configure` the views the content added to the hosting view. One that has
    /// moved into the group, as a kept text field does, is inside it.
    func drawGroup(_ api: String, transform: CGAffineTransform = .identity, holding draw: () -> Preferences,
                   configure: @escaping @MainActor (EffectGroupView, UIView, [UIView]) -> Void) -> Preferences {
        guard !HiddenLayout.active, let host else { return draw() }
        let destination = drawingView ?? host
        let group = EffectGroupView(frame: destination.bounds)
        group.bounds = destination.bounds
        group.layer.anchorPoint = .zero
        group.layer.position = destination.bounds.origin
        destination.addSubview(group)
        formViews.append(group)
        let previous = drawingView
        drawingView = group
        let outside = host.subviews.filter { $0 !== group }.map(ObjectIdentifier.init)
        let outer = effectTransform
        effectTransform = transform.concatenating(outer)
        let preferences = noting({ self.drawGroup(api, transform: transform, holding: $0, configure: configure) }, draw)
        effectTransform = outer
        drawingView = previous
        let before = Set(outside)
        let stayed = host.subviews.filter { $0 !== group && !before.contains(ObjectIdentifier($0)) }
        configure(group, destination, stayed)
        return preferences
    }
}

extension ViewEngine {
    /// Calls `apply` with each drawn part of a layer. A group within stands for its parts unless it
    /// composes them.
    func eachPart(_ layer: CALayer, _ apply: (CALayer) -> Void) {
        let group = formViews.lazy.compactMap { $0 as? EffectGroupView }.first { $0.layer === layer }
        guard let group, !group.composes else { return apply(layer) }
        for child in layer.sublayers ?? [] { eachPart(child, apply) }
    }

    /// The bounds of what a part draws, in its coordinates, for a group that composes: the union of
    /// its parts' frames, without their turns and scales, cut by its own clip. Nil for another layer.
    func drawnExtent(_ layer: CALayer) -> CGRect? {
        guard formViews.contains(where: { $0 is EffectGroupView && $0.layer === layer }) else { return nil }
        var union = CGRect.null
        for child in layer.sublayers ?? [] where !child.isHidden {
            let own = drawnExtent(child) ?? child.bounds
            union = union.union(own.offsetBy(dx: child.position.x - child.anchorPoint.x * child.bounds.width - child.bounds.minX,
                                             dy: child.position.y - child.anchorPoint.y * child.bounds.height - child.bounds.minY))
        }
        if let clip = nashiLayerClipBounds(layer) { union = union.intersection(clip) }
        return union
    }
}

private extension ViewEngine {
    /// A scale of plain color layers alone needs no group: the layers take the scaled frames, mirrored by
    /// a negative factor, and an effect from around the scale reaches each in its own units.
    func scaleInPlace(_ group: EffectGroupView, by transform: CGAffineTransform, in destination: UIView) -> Bool {
        let layers = group.layer.sublayers ?? []
        guard transform.b == 0, transform.c == 0, group.subviews.isEmpty, layers.allSatisfy({ layer in
            colorLayers.contains { $0 === layer } && type(of: layer) == CALayer.self && !layer.nashiHasContents
                && layer.sublayers?.isEmpty != false && layer.cornerRadius == 0
                && layer.borderWidth == 0 && layer.transform.m12 == 0 && layer.transform.m21 == 0
        }) else { return false }
        let shift = destination.convert(CGPoint.zero, from: host?.window)
        for layer in layers {
            let previous = layer.transform
            layer.transform = CATransform3DIdentity
            let window = layer.frame.offsetBy(dx: -shift.x, dy: -shift.y)
            layer.frame = window.applying(transform).offsetBy(dx: shift.x, dy: shift.y)
            layer.transform = transform.a < 0 || transform.d < 0
                ? CATransform3DScale(previous, transform.a < 0 ? -1 : 1, transform.d < 0 ? -1 : 1, 1) : previous
            destination.layer.addSublayer(layer)
        }
        group.removeFromSuperview()
        formViews.removeAll { $0 === group }
        return true
    }
}

/// Draws the children of a stack from back to front by `zIndex`; a touch meets the front one first.
@MainActor internal func drawStacked(_ children: [ViewLayout], in frames: [CGRect], proposals: [CGSize]) -> Preferences {
    let order = frames.indices.sorted {
        (children[$0].traits.zIndex ?? 0, $0) < (children[$1].traits.zIndex ?? 0, $1)
    }
    let engine = ViewEngine.drawing
    let earlier = engine?.tapRegions ?? []
    var drawn = Array(repeating: Preferences(), count: frames.count)
    var regions: [[ViewEngine.TapRegion]] = []
    for index in order {
        engine?.tapRegions = []
        drawn[index] = children[index].render(in: frames[index], proposal: proposals[index])
        regions.append(engine?.tapRegions ?? [])
    }
    engine?.tapRegions = earlier + regions.reversed().joined()
    var preferences: Preferences = [:]
    for part in drawn { merge(&preferences, part) }
    return preferences
}

/// Holds what an effect draws. A touch passes through it to the hosting view.
internal final class EffectGroupView: UIView {
    /// Whether it clips or transforms what it holds, which an effect from around it then takes whole.
    var composes = false
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }
}

internal nonisolated struct ContentShapeKindView<Content: View, S: Shape>: View, LayoutView {
    let content: Content
    let kind: ContentShapeKinds
    let shape: S
    let eoFill: Bool
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        // The other kinds shape previews, pointer effects and the accessibility frame, not a touch.
        if kind.contains(.interaction) {
            return ContentShapeLayoutView(content: content, shape: shape, eoFill: eoFill)
                .layout(engine: engine, node: node, environment: environment, revision: revision)
        }
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

internal nonisolated struct EffectView<Content: View>: View, LayoutView {
    enum Effect {
        case clip, clipShape(any Shape, FillStyle)
        case shadow(Color, radius: CGFloat, x: CGFloat, y: CGFloat)
        case scale(x: CGFloat, y: CGFloat, anchor: UnitPoint), rotation(Angle, anchor: UnitPoint)
        case brightness(Double), saturation(Double)
        case position(CGPoint), zIndex(Double), hitTesting(Bool)
    }
    let content: Content
    let effect: Effect
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        requireFiniteArguments()
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        guard let members = child.members, members.count > 1 else {
            var result = modified(child, engine: engine, node: node, environment: environment)
            result.members = child.members?.map { modified($0, engine: engine, node: node, environment: environment) }
            return result
        }
        let changed = members.map { modified($0, engine: engine, node: node, environment: environment) }
        let axis = EvaluationContext.overlaysContent.value ? nil : stackAxis.value ?? false
        var result = stackLayout(changed, axis: axis, spacing: nil, alignment: .center, environment: environment)
        result.members = changed
        return result
    }

    private func requireFiniteArguments() {
        let (values, api): ([CGFloat], String) = switch effect {
        case .clip, .clipShape, .hitTesting: ([], "")
        case let .shadow(_, radius, x, y): ([radius, x, y, radius < 0 ? .nan : 0], "View.shadow(color:radius:x:y:)")
        case let .scale(x, y, anchor): ([x, y, anchor.x, anchor.y], "View.scaleEffect(x:y:anchor:)")
        case let .rotation(angle, anchor): ([angle.radians, anchor.x, anchor.y], "View.rotationEffect(_:anchor:)")
        case let .brightness(amount): ([amount], "View.brightness(_:)")
        case let .saturation(amount): ([amount], "View.saturation(_:)")
        case let .position(point): ([point.x, point.y], "View.position(_:)")
        case let .zIndex(value): ([value], "View.zIndex(_:)")
        }
        guard values.allSatisfy({ $0.isFinite }) else { nashiUnimplemented(api) }
    }

    @MainActor private func modified(_ layout: ViewLayout, engine: ViewEngine, node: ViewNode,
                                     environment: EnvironmentValues) -> ViewLayout {
        var result = layout
        let rightToLeft = environment.layoutDirection == .rightToLeft
        switch effect {
        case let .zIndex(value):
            // The value nearest the view holds.
            result.traits.zIndex = layout.traits.zIndex ?? value
        case let .position(point):
            return positioned(layout, at: point, rightToLeft: rightToLeft)
        case let .hitTesting(enabled):
            guard !enabled else { break }
            result.traits.ignoresHits = true
            result.draw = { rect, proposal in
                let taps = engine.tapRegions, drags = engine.dragRegions.count, searches = engine.searchInputRegions.count
                let preferences = engine.drawGroup("View.allowsHitTesting(_:)", { layout.draw(rect, proposal) }) { group, _ in
                    group.isUserInteractionEnabled = false
                }
                engine.tapRegions = taps
                engine.dragRegions.removeSubrange(drags...)
                engine.searchInputRegions.removeSubrange(searches...)
                return preferences
            }
        case .clip, .clipShape:
            result.draw = { rect, proposal in
                clipped(layout, in: rect, proposal: proposal, engine: engine, rightToLeft: rightToLeft)
            }
        case let .shadow(color, radius, x, y):
            result.draw = { rect, proposal in
                let painted = environment.resolved(color.uiColor).cgColor
                return filtered(layout, in: rect, proposal: proposal, engine: engine, api: "View.shadow(color:radius:x:y:)") {
                    nashiAddLayerShadow($0, painted, radius, CGSize(width: x, height: y))
                }
            }
        case let .brightness(amount):
            result.draw = { rect, proposal in
                filtered(layout, in: rect, proposal: proposal, engine: engine, api: "View.brightness(_:)") {
                    nashiAddLayerColorMatrix($0, [1, 0, 0, amount, 0, 1, 0, amount, 0, 0, 1, amount])
                }
            }
        case let .saturation(amount):
            // A negative amount is gray. The weights are those of Rec. 709, on encoded values.
            let s = max(0, amount)
            let weights: [CGFloat] = [0.2126, 0.7152, 0.0722]
            var matrix = [CGFloat](repeating: 0, count: 12)
            for row in 0..<3 {
                for column in 0..<3 { matrix[row * 4 + column] = (1 - s) * weights[column] + (row == column ? s : 0) }
            }
            result.draw = { rect, proposal in
                filtered(layout, in: rect, proposal: proposal, engine: engine, api: "View.saturation(_:)") {
                    nashiAddLayerColorMatrix($0, matrix)
                }
            }
        case .scale, .rotation:
            let effect = effect
            let transform: @MainActor (CGRect) -> CGAffineTransform = { rect in
                Self.transform(Self.shown(effect, of: node, engine: engine), in: rect, rightToLeft: rightToLeft)
            }
            let inner = layout.traits.transform
            result.traits.transform = { rect in
                (inner?(rect) ?? .identity).concatenating(transform(rect))
            }
            result.draw = { rect, proposal in
                transformed(layout, by: transform(rect), in: rect, proposal: proposal, engine: engine)
            }
        }
        return result
    }

    /// A scale and its anchor are shown part of the way while a change of them is animated.
    @MainActor private static func shown(_ effect: Effect, of node: ViewNode, engine: ViewEngine) -> Effect {
        guard case let .scale(x, y, anchor) = effect else { return effect }
        let values = engine.animation.shown([x, y, anchor.x, anchor.y].map(Double.init), of: node, engine: engine, costPart: .passScale)
        return .scale(x: values[0], y: values[1], anchor: UnitPoint(x: values[2], y: values[3]))
    }

    private static func transform(_ effect: Effect, in rect: CGRect, rightToLeft: Bool) -> CGAffineTransform {
        let anchor: UnitPoint
        let linear: CGAffineTransform
        switch effect {
        case let .scale(x, y, at): (anchor, linear) = (at, CGAffineTransform(scaleX: x, y: y))
        case let .rotation(angle, at):
            // In right to left the whole turn is mirrored.
            (anchor, linear) = (at, CGAffineTransform(rotationAngle: rightToLeft ? -angle.radians : angle.radians))
        default: return .identity
        }
        let x = rect.minX + rect.width * (rightToLeft ? 1 - anchor.x : anchor.x)
        let y = rect.minY + rect.height * anchor.y
        return CGAffineTransform(translationX: -x, y: -y).concatenating(linear)
            .concatenating(CGAffineTransform(translationX: x, y: y))
    }

    @MainActor private func transformed(_ layout: ViewLayout, by transform: CGAffineTransform, in rect: CGRect,
                                        proposal: CGSize, engine: ViewEngine) -> Preferences {
        // The identity changes nothing, so it holds UIKit content too.
        guard !transform.isIdentity else { return layout.draw(rect, proposal) }
        let api = "View.scaleEffect(x:y:anchor:)"
        let taps = engine.tapRegions, drags = engine.dragRegions.count, searches = engine.searchInputRegions.count
        engine.tapRegions = []
        let preferences = engine.drawGroup(api, transform: transform, { layout.draw(rect, proposal) }) { group, destination in
            group.composes = true
            if engine.scaleInPlace(group, by: transform, in: destination) { return }
            guard transform.a * transform.d - transform.b * transform.c != 0 else {
                group.isHidden = true
                return
            }
            // The same map in the coordinates of the destination, then of the group's own origin.
            let shift = destination.convert(CGPoint.zero, from: engine.host?.window)
            let origin = destination.bounds.origin
            let local = CGAffineTransform(translationX: origin.x - shift.x, y: origin.y - shift.y)
                .concatenating(transform)
                .concatenating(CGAffineTransform(translationX: shift.x - origin.x, y: shift.y - origin.y))
            group.layer.setAffineTransform(local)
        }
        engine.tapRegions = taps + engine.tapRegions.compactMap { $0.mapped(by: transform) }
        // A slider or a search field under a turn or a scale is not mapped to its touches.
        guard drags == engine.dragRegions.count && searches == engine.searchInputRegions.count else {
            nashiUnimplemented(api)
        }
        return preferences
    }

    @MainActor private func clipped(_ layout: ViewLayout, in rect: CGRect, proposal: CGSize, engine: ViewEngine,
                                    rightToLeft: Bool) -> Preferences {
        engine.drawGroup("View.clipShape(_:style:)", { layout.draw(rect, proposal) }) { group, destination in
            let frame = destination.convert(rect, from: engine.host?.window)
            group.composes = true
            switch effect {
            case .clip:
                // The recorded edges are smooth with and without `antialiased`.
                nashiSetLayerClip(group.layer, CGPath(rect: frame, transform: nil), false, true)
            case let .clipShape(shape, style):
                var path = shape.path(in: CGRect(origin: .zero, size: rect.size)).drawnOutline
                if rightToLeft { path = path.mirrored(width: rect.width) }
                nashiSetLayerClip(group.layer, path.cgPath(at: frame.origin), style.isEOFilled, style.isAntialiased)
            default: break
            }
        }
    }

    /// Filters each drawn part by itself, as opacity fades each.
    @MainActor private func filtered(_ layout: ViewLayout, in rect: CGRect, proposal: CGSize, engine: ViewEngine,
                                     api: String, _ apply: @escaping (CALayer) -> Void) -> Preferences {
        engine.drawGroup(api, { layout.draw(rect, proposal) }) { group, _ in
            for layer in group.layer.sublayers ?? [] { engine.eachPart(layer, apply) }
        }
    }

    @MainActor private func positioned(_ layout: ViewLayout, at point: CGPoint, rightToLeft: Bool) -> ViewLayout {
        // The view fills what it is offered; a dimension left open takes the child's.
        func answer(_ offer: CGSize) -> CGSize {
            let child = layout.size(offer)
            func take(_ offered: CGFloat, _ own: CGFloat) -> CGFloat {
                offered.isNaN || offered == .greatestFiniteMagnitude ? own : max(0, offered)
            }
            return CGSize(width: take(offer.width, child.width), height: take(offer.height, child.height))
        }
        let child = PlacedRect()
        var result = ViewLayout(count: layout.count, options: layout.options, sizing: answer, draw: { rect, proposal in
            let size = layout.size(proposal)
            let x = rightToLeft ? rect.maxX - point.x : rect.minX + point.x
            child.rect = CGRect(x: x - size.width / 2, y: rect.minY + point.y - size.height / 2,
                                width: size.width, height: size.height)
            return layout.render(in: child.rect, proposal: proposal)
        })
        // A gesture written outside meets the child where it is drawn, not the area around it.
        result.hitShape = layout.hitShape
        result.hitEvenOdd = layout.hitEvenOdd
        result.traits.zIndex = layout.traits.zIndex
        result.traits.ignoresHits = layout.traits.ignoresHits
        result.traits.area = { _ in layout.traits.area?(child.rect) ?? child.rect }
        result.traits.positioned = true
        if let inner = layout.traits.transform {
            let onChild: @MainActor (CGRect) -> CGAffineTransform = { _ in inner(child.rect) }
            result.traits.transform = onChild
        }
        return result
    }
}

@MainActor private final class PlacedRect {
    var rect = CGRect.null
}

extension Path {
    func cgPath(at origin: CGPoint) -> CGPath {
        let result = CGMutablePath()
        func moved(_ p: CGPoint) -> CGPoint { CGPoint(x: p.x + origin.x, y: p.y + origin.y) }
        for element in elements {
            switch element {
            case .move(let p): result.move(to: moved(p))
            case .line(let p): result.addLine(to: moved(p))
            case .quadCurve(let p, let c): result.addQuadCurve(to: moved(p), control: moved(c))
            case .curve(let p, let a, let b): result.addCurve(to: moved(p), control1: moved(a), control2: moved(b))
            case .closeSubpath: result.closeSubpath()
            }
        }
        return result
    }
}

@_silgen_name("_NashiLayerClipBounds")
private func nashiLayerClipBounds(_ layer: CALayer) -> CGRect?

@_silgen_name("_NashiSetLayerClip")
@MainActor
private func nashiSetLayerClip(_ layer: CALayer, _ path: CGPath, _ evenOdd: Bool, _ antialiased: Bool)

@_silgen_name("_NashiAddLayerShadow")
@MainActor
private func nashiAddLayerShadow(_ layer: CALayer, _ color: CGColor, _ radius: CGFloat, _ offset: CGSize)

@_silgen_name("_NashiAddLayerColorMatrix")
@MainActor
private func nashiAddLayerColorMatrix(_ layer: CALayer, _ matrix: [CGFloat])
