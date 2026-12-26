// SPDX-License-Identifier: Apache-2.0

// Gradients as shape styles and views, from docs/spec/SwiftUI/Gradients.md.
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
internal import NashiRuntime

@frozen public nonisolated struct UnitPoint: BitwiseCopyable, Equatable, Hashable, Sendable {
    public var x: CGFloat
    public var y: CGFloat
    public init() { self.init(x: 0, y: 0) }
    public init(x: CGFloat, y: CGFloat) { self.x = x; self.y = y }
    public static let zero: UnitPoint = UnitPoint(x: 0, y: 0)
    public static let topLeading: UnitPoint = UnitPoint(x: 0, y: 0)
    public static let top: UnitPoint = UnitPoint(x: 0.5, y: 0)
    public static let topTrailing: UnitPoint = UnitPoint(x: 1, y: 0)
    public static let leading: UnitPoint = UnitPoint(x: 0, y: 0.5)
    public static let center: UnitPoint = UnitPoint(x: 0.5, y: 0.5)
    public static let trailing: UnitPoint = UnitPoint(x: 1, y: 0.5)
    public static let bottomLeading: UnitPoint = UnitPoint(x: 0, y: 1)
    public static let bottom: UnitPoint = UnitPoint(x: 0.5, y: 1)
    public static let bottomTrailing: UnitPoint = UnitPoint(x: 1, y: 1)
}

@frozen public nonisolated struct Gradient: Equatable, Hashable, Sendable {
    @frozen public nonisolated struct Stop: Equatable, Hashable, Sendable {
        public var color: Color
        public var location: CGFloat
        public init(color: Color, location: CGFloat) { self.color = color; self.location = location }
    }

    public var stops: [Gradient.Stop]
    public init(colors: [Color]) {
        let last = CGFloat(max(1, colors.count - 1))
        stops = colors.enumerated().map { Stop(color: $1, location: CGFloat($0) / last) }
    }
    public init(stops: [Gradient.Stop]) { self.stops = stops }
}

@frozen public nonisolated struct LinearGradient: ShapeStyle {
    internal let gradientPaint: GradientPaint
    public nonisolated init(gradient: Gradient, startPoint: UnitPoint, endPoint: UnitPoint) { gradientPaint = GradientPaint(stops: gradient.stops, geometry: .linear(start: startPoint, end: endPoint)) }
    public nonisolated init(colors: [Color], startPoint: UnitPoint, endPoint: UnitPoint) { self.init(gradient: Gradient(colors: colors), startPoint: startPoint, endPoint: endPoint) }
    public nonisolated init(stops: [Gradient.Stop], startPoint: UnitPoint, endPoint: UnitPoint) { self.init(gradient: Gradient(stops: stops), startPoint: startPoint, endPoint: endPoint) }
}

extension LinearGradient: View {}

extension LinearGradient: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        gradientLayout(gradientPaint, engine: engine, environment: environment, node: node)
    }
}

extension ShapeStyle where Self == LinearGradient {
    public nonisolated static func linearGradient(colors: [Color], startPoint: UnitPoint, endPoint: UnitPoint) -> LinearGradient { LinearGradient(colors: colors, startPoint: startPoint, endPoint: endPoint) }
    public nonisolated static func linearGradient(stops: [Gradient.Stop], startPoint: UnitPoint, endPoint: UnitPoint) -> LinearGradient { LinearGradient(stops: stops, startPoint: startPoint, endPoint: endPoint) }
}

@frozen public nonisolated struct RadialGradient: ShapeStyle {
    internal let gradientPaint: GradientPaint
    public nonisolated init(gradient: Gradient, center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) { gradientPaint = GradientPaint(stops: gradient.stops, geometry: .radial(center: center, start: startRadius, end: endRadius)) }
    public nonisolated init(colors: [Color], center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) { self.init(gradient: Gradient(colors: colors), center: center, startRadius: startRadius, endRadius: endRadius) }
    public nonisolated init(stops: [Gradient.Stop], center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) { self.init(gradient: Gradient(stops: stops), center: center, startRadius: startRadius, endRadius: endRadius) }
}

extension RadialGradient: View {}

extension RadialGradient: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        gradientLayout(gradientPaint, engine: engine, environment: environment, node: node)
    }
}

extension ShapeStyle where Self == RadialGradient {
    public nonisolated static func radialGradient(colors: [Color], center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) -> RadialGradient { RadialGradient(colors: colors, center: center, startRadius: startRadius, endRadius: endRadius) }
    public nonisolated static func radialGradient(stops: [Gradient.Stop], center: UnitPoint, startRadius: CGFloat, endRadius: CGFloat) -> RadialGradient { RadialGradient(stops: stops, center: center, startRadius: startRadius, endRadius: endRadius) }
}

@frozen public nonisolated struct AnyShapeStyle: ShapeStyle {
    internal let base: any ShapeStyle
    public init<S>(_ style: S) where S : ShapeStyle { base = (style as? AnyShapeStyle)?.base ?? style }
}

/// What a gradient paints, before its colors are resolved and its unit points are mapped.
@usableFromInline internal nonisolated struct GradientPaint: Hashable, Sendable {
    enum Geometry: Hashable, Sendable {
        case linear(start: UnitPoint, end: UnitPoint)
        case radial(center: UnitPoint, start: CGFloat, end: CGFloat)
    }
    var stops: [Gradient.Stop]
    var geometry: Geometry
}

extension ForegroundPaint {
    /// The paint of an erased or a gradient style; nil for another style.
    static func wrappedOrGradient(_ style: some ShapeStyle) -> ForegroundPaint? {
        if let erased = style as? AnyShapeStyle { return ForegroundPaint(erased.base) }
        return gradient(of: style)
    }

    /// The paint of a gradient style; nil for another style.
    static func gradient(of style: some ShapeStyle) -> ForegroundPaint? {
        if let linear = style as? LinearGradient { return .gradient(linear.gradientPaint) }
        if let radial = style as? RadialGradient { return .gradient(radial.gradientPaint) }
        return nil
    }
}

extension EnvironmentValues {
    /// The gradient that content with this style of its own is drawn in, if it is one.
    internal func foregroundGradient(own: ForegroundPaint? = nil) -> ResolvedGradient? {
        guard case let .gradient(paint) = own?.over(foregroundPaint) ?? foregroundPaint else { return nil }
        return ResolvedGradient(paint, environment: self)
    }
}

extension EnvironmentValues {
    /// The color text is rendered in: white where a gradient is to replace it.
    internal func textMaskColor(own: ForegroundPaint?) -> UIColor {
        foregroundGradient(own: own) == nil ? foregroundColor(own: own) : .white
    }

    /// Rendered text in its gradient, if it has one.
    @MainActor internal func paintedText(_ image: UIImage, own: ForegroundPaint?, visible: CGRect, mapping: CGRect) -> UIImage? {
        guard let gradient = foregroundGradient(own: own) else { return image }
        let key = TextGradientKey(image, paint: gradient.paint, visible: visible, mapping: mapping)
        let pixels = image.cgImage.map { $0.width * $0.height } ?? 0
        func painted() -> UIImage? { gradient.image(over: image, visible: visible, mapping: mapping) }
        guard pixels <= 1 << 24 else { return painted() }
        return TextCache.value(key, in: \.gradients, holding: pixels * 4, make: painted)
    }
}

/// A gradient foreground wins over the tint (SwiftUI/Gradients/button_label_foreground).
@MainActor internal func gradientForegroundPaint(_ environment: EnvironmentValues) -> ShapePaint? {
    environment.foregroundGradient().map { ShapePaint(operation: .fill(FillStyle()), color: nil, gradient: $0) }
}

/// How a shape paints a style; nil for a style that has no drawing.
@MainActor internal func shapePaint(_ style: some ShapeStyle, operation: ShapeOperation, environment: EnvironmentValues) -> ShapePaint? {
    let erased = style as? AnyShapeStyle
    let base: any ShapeStyle = erased?.base ?? style
    if let color = Color(style: base) {
        return ShapePaint(operation: operation, color: environment.resolved(color.uiColor))
    }
    if case let .gradient(paint) = ForegroundPaint.gradient(of: base) {
        return ShapePaint(operation: operation, color: nil, gradient: ResolvedGradient(paint, environment: environment))
    }
    if base is TintShapeStyle {
        return ShapePaint(operation: operation, color: environment.foregroundColor(own: .tint))
    }
    // An erased hierarchical style is a level of the foreground style around it.
    guard erased != nil, let hierarchical = base as? HierarchicalShapeStyle else { return nil }
    let level = ForegroundPaint.level(hierarchical.level)
    if let gradient = environment.foregroundGradient(own: level) {
        return ShapePaint(operation: operation, color: nil, gradient: gradient)
    }
    return ShapePaint(operation: operation, color: environment.foregroundColor(own: level))
}

/// Fills the rectangle a view is given. `mapping`, in window coordinates, is the rectangle of the unit points.
@MainActor private func gradientLayout(_ paint: GradientPaint, engine: ViewEngine, environment: EnvironmentValues, node: ViewNode, mapping: CGRect? = nil) -> ViewLayout {
    ViewLayout(count: 1, draw: { rect, _ in
        guard !HiddenLayout.active else { return [:] }
        let scale = UIScreen.main.scale
        let size = CGSize(width: (rect.width * scale).rounded(.toNearestOrEven) / scale,
                          height: (rect.height * scale).rounded(.toNearestOrEven) / scale)
        var shape = ShapePaint(operation: .fill(FillStyle()), color: nil, gradient: ResolvedGradient(paint, environment: environment))
        shape.mapping = mapping.map { $0.offsetBy(dx: -rect.minX, dy: -rect.minY) } ?? CGRect(origin: .zero, size: size)
        engine.drawShape(Path(CGRect(origin: .zero, size: size)), paint: shape, at: rect.origin, keepingIn: node)
        return [:]
    })
}

private nonisolated struct MappedGradient: View, LayoutView {
    let paint: GradientPaint
    let mapping: CGRect
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        gradientLayout(paint, engine: engine, environment: environment, node: node, mapping: mapping)
    }
}

/// A gradient behind a view: it reaches into the safe area and stays mapped to the view's own rectangle.
private nonisolated struct GradientBackdrop: View, LayoutView {
    let paint: GradientPaint
    let edges: Edge.Set
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        ViewLayout(count: 1, draw: { rect, proposal in
            let fill = MappedGradient(paint: paint, mapping: rect).reachingSafeArea(edges)
            return engine.build(fill, node: node.child(0), environment: environment, revision: revision).render(in: rect, proposal: proposal)
        })
    }
}

extension StyleLayoutView {
    @MainActor func styledLayout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let api = inFront ? "View.overlay(_:ignoresSafeAreaEdges:)" : "View.background(_:ignoresSafeAreaEdges:)"
        func layered(_ layer: some View) -> ViewLayout {
            LayeredLayoutView(content: content, background: layer, alignment: .center, inFront: inFront)
                .layout(engine: engine, node: node, environment: environment, revision: revision)
        }
        guard let paint = shapePaint(style, operation: .fill(FillStyle()), environment: environment) else { nashiUnimplemented(api) }
        if let gradient = paint.gradient { return layered(GradientBackdrop(paint: gradient.paint, edges: edges)) }
        guard let color = paint.color else { nashiUnimplemented(api) }
        return layered(Color(color).reachingSafeArea(edges))
    }
}
