// SPDX-License-Identifier: Apache-2.0

// Forms of overlay and background: docs/spec/SwiftUI/OverlaysAndBackgrounds.md.

import UIKit
internal import NashiRuntime

public extension View {
    @_disfavoredOverload nonisolated func overlay<Overlay>(_ overlay: Overlay, alignment: Alignment = .center) -> some View where Overlay : View { LayeredLayoutView(content: self, background: overlay, alignment: alignment, inFront: true) }
    nonisolated func overlay<V>(alignment: Alignment = .center, @ViewBuilder content: () -> V) -> some View where V : View { LayeredLayoutView(content: self, background: content(), alignment: alignment, inFront: true) }
    nonisolated func overlay<S>(_ style: S, ignoresSafeAreaEdges edges: Edge.Set = .all) -> some View where S : ShapeStyle { StyleLayoutView(content: self, style: style, edges: edges, inFront: true) }
    nonisolated func overlay<S, T>(_ style: S, in shape: T, fillStyle: FillStyle = FillStyle()) -> some View where S : ShapeStyle, T : Shape {
        LayeredLayoutView(content: self, background: ShapeLayer(shape: shape, style: style, fill: fillStyle, api: "View.overlay(_:in:fillStyle:)"), alignment: .center, inFront: true)
    }

    @_disfavoredOverload nonisolated func background<Background>(_ background: Background, alignment: Alignment = .center) -> some View where Background : View { LayeredLayoutView(content: self, background: background, alignment: alignment) }
    nonisolated func background<V>(alignment: Alignment = .center, @ViewBuilder content: () -> V) -> some View where V : View { LayeredLayoutView(content: self, background: content(), alignment: alignment) }
    nonisolated func background<S>(_ style: S, ignoresSafeAreaEdges edges: Edge.Set = .all) -> some View where S : ShapeStyle { StyleLayoutView(content: self, style: style, edges: edges) }
    nonisolated func background(ignoresSafeAreaEdges edges: Edge.Set = .all) -> some View { StyleLayoutView(content: self, style: DefaultBackgroundStyle(), edges: edges) }
    nonisolated func background<S, T>(_ style: S, in shape: T, fillStyle: FillStyle = FillStyle()) -> some View where S : ShapeStyle, T : Shape {
        LayeredLayoutView(content: self, background: ShapeLayer(shape: shape, style: style, fill: fillStyle, api: "View.background(_:in:fillStyle:)"), alignment: .center)
    }
    nonisolated func background<S, T>(_ style: S, in shape: T, fillStyle: FillStyle = FillStyle()) -> some View where S : ShapeStyle, T : InsettableShape {
        LayeredLayoutView(content: self, background: ShapeLayer(shape: shape, style: style, fill: fillStyle, api: "View.background(_:in:fillStyle:)"), alignment: .center)
    }
    nonisolated func background<S>(in shape: S, fillStyle: FillStyle = FillStyle()) -> some View where S : Shape {
        LayeredLayoutView(content: self, background: ShapeLayer(shape: shape, style: DefaultBackgroundStyle(), fill: fillStyle, api: "View.background(in:fillStyle:)"), alignment: .center)
    }
    nonisolated func background<S>(in shape: S, fillStyle: FillStyle = FillStyle()) -> some View where S : InsettableShape {
        LayeredLayoutView(content: self, background: ShapeLayer(shape: shape, style: DefaultBackgroundStyle(), fill: fillStyle, api: "View.background(in:fillStyle:)"), alignment: .center)
    }
}

/// The style of the forms that take none (D10, D15).
private struct DefaultBackgroundStyle: ShapeStyle {}

/// The color a layer draws in a plain color style; nil for a gradient, an erased or an unknown style.
private func layerColor(_ style: some ShapeStyle, _ environment: EnvironmentValues) -> Color? {
    if let color = Color(style: style) { return color }
    if style is DefaultBackgroundStyle { return Color(.systemBackground) }
    // What a level is in a dark bar is not known.
    guard let style = style as? HierarchicalShapeStyle, style.level < 2, !environment[DarkBarItemKey.self] else { return nil }
    let header = environment[ListHeaderKey.self]
    let base: UIColor
    if let content = environment.buttonContent {
        // Known for an enabled button under the default tint: the levels are those of that tint.
        guard environment.isEnabled, environment.tint == nil, environment.foregroundPaint == nil, !header,
              content.drawn == environment.resolved(.systemBlue) else { return nil }
        base = .systemBlue
    } else {
        switch environment.foregroundPaint {
        case .level where header: return nil
        case nil, .level:
            // A list's header starts one label level below other content.
            let labels: [UIColor] = [.label, .secondaryLabel, .tertiaryLabel]
            return Color(labels[style.level + (header ? 1 : 0)])
        case let .color(color): base = color.uiColor
        case .tint, .gradient, .faded: return nil
        }
        guard !header else { return nil }
    }
    if style.level == 0 { return Color(base) }
    // The second level of a color is that color at half its opacity.
    let resolved = environment.resolved(base)
    return Color(resolved.withAlphaComponent(resolved.cgColor.alpha / 2))
}

internal nonisolated struct LayeredLayoutView<Content: View, Background: View>: View, LayoutView {
    let content: Content
    let background: Background
    let alignment: Alignment
    var inFront = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let position = engine.updatePosition
        let (child, leaving) = engine.buildingLayeredContent {
            engine.build(content, node: node.child(0), environment: environment, revision: revision)
        }
        // A layer's appearance actions run before the view's.
        let contentUpdates = engine.takeUpdates(from: position)
        func layered(_ member: ViewLayout, memberIndex: Int) -> ViewLayout {
            let base = leaving.carried(by: member, at: memberIndex)
            let layer = leaving.layer {
                EvaluationContext.overlaysContent.withValue(true) {
                    stackAxis.$value.withValue(nil) {
                        engine.build(background, node: node.child(memberIndex + 1), environment: environment, revision: revision)
                    }
                }
            }
            return ViewLayout(count: base.count, options: base.options, transition: base.transition, isScrollingList: base.isScrollingList, sizing: base.size, spacer: base.spacer, zeroSpacingEdges: base.zeroSpacingEdges, textSpacing: base.textSpacing, draw: { rect, proposal in
                let layerRect = placed(layer.size(rect.size), in: rect, alignment: alignment, environment: environment)
                if inFront {
                    let earlier = engine.tapRegions
                    engine.tapRegions = []
                    var preferences = base.render(in: rect, proposal: proposal)
                    let baseRegions = engine.tapRegions
                    engine.tapRegions = []
                    merge(&preferences, layer.render(in: layerRect, proposal: rect.size))
                    engine.tapRegions = earlier + engine.tapRegions + baseRegions
                    return preferences
                }
                var preferences = layer.render(in: layerRect, proposal: rect.size)
                let contentPreferences = base.render(in: rect, proposal: proposal)
                if base.isScrollingList {
                    // A list contributes its default for keys produced only by its background.
                    for key in Array(preferences.keys) where contentPreferences[key] == nil {
                        guard var preference = preferences[key] else { continue }
                        preference.value = preference.reduce(preference.value, preference.defaultValue())
                        preference.individualValues = nil
                        preferences[key] = preference
                    }
                }
                merge(&preferences, contentPreferences)
                return preferences
            }).withBaselines(of: base)
        }
        if let members = child.members, inFront || members.count > 1 {
            let decorated = members.enumerated().map { layered($0.element, memberIndex: $0.offset) }
            engine.appendUpdates(contentUpdates)
            let axis = inFront ? stackAxis.value : (EvaluationContext.overlaysContent.value ? nil : stackAxis.value ?? false)
            var result = stackLayout(decorated, axis: axis, spacing: nil, alignment: .center, environment: environment)
            result.members = decorated
            result.options = decorated.flatMap(\.options)
            result.barButton = child.barButton
            return result
        }
        var result = layered(child, memberIndex: 0)
        engine.appendUpdates(contentUpdates)
        result.barButton = child.barButton
        result.isImage = child.isImage
        result.isText = child.isText
        return result
    }
}

extension View {
    /// The reach of a style layer into the safe area.
    nonisolated func reachingSafeArea(_ edges: Edge.Set) -> some View {
        LayoutModifierView(content: self, operation: .safe(.all, edges, ofStyle: true))
    }
}

internal nonisolated struct StyleLayoutView<Content: View, Style: ShapeStyle>: View, LayoutView {
    let content: Content
    let style: Style
    let edges: Edge.Set
    var inFront = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        guard let color = layerColor(style, environment) else {
            return styledLayout(engine: engine, node: node, environment: environment, revision: revision)
        }
        return LayeredLayoutView(content: content, background: color.reachingSafeArea(edges), alignment: .center, inFront: inFront)
            .layout(engine: engine, node: node, environment: environment, revision: revision)
    }
}

/// A shape filled behind or in front of a view, in the bounds of that view (D13).
private nonisolated struct ShapeLayer<S: Shape, Style: ShapeStyle>: View, LayoutView {
    let shape: S
    let style: Style
    let fill: FillStyle
    let api: String
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let paint = layerColor(style, environment).map {
            ShapePaint(operation: .fill(fill), color: environment.resolved($0.uiColor))
        } ?? shapePaint(style, operation: .fill(fill), environment: environment)
        return shapeLayout(shape, engine: engine, node: node, environment: environment, revision: revision, paint: paint, api: api)
    }
}
