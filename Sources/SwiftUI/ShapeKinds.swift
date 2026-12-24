// SPDX-License-Identifier: Apache-2.0

// Circle, Ellipse, Capsule, UnevenRoundedRectangle and the stroke forms: docs/spec/SwiftUI/ShapeKinds.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

/// A shape whose view does not take all of the proposal (Shapes `viewSizing` is nil for all of it).
internal nonisolated protocol SizedShape: Shape {
    var viewSizing: (@MainActor (CGSize) -> CGSize)? { get }
}

@frozen public nonisolated struct Circle: BitwiseCopyable, InsettableShape, Sendable {
    public init() {}
    public nonisolated func path(in rect: CGRect) -> Path {
        guard !rect.isNull else { return Path() }
        // The square keeps the rectangle's origin and sizes (circle_path_degenerate).
        var square = rect
        if rect.width > rect.height {
            square.origin.x += (rect.width - rect.height) / 2
            square.size.width = rect.height
        } else if rect.height > rect.width {
            square.origin.y += (rect.height - rect.width) / 2
            square.size.height = rect.width
        }
        return Path(ellipseIn: square)
    }
    public nonisolated func inset(by amount: CGFloat) -> some InsettableShape {
        InsetKind(shape: self, amount: amount)
    }
}

extension Circle: SizedShape {
    /// The square of the smaller specified side, 10 with none (circle_unbounded, circle_frames).
    var viewSizing: (@MainActor (CGSize) -> CGSize)? {
        { proposal in
            let sides = [proposal.width, proposal.height].filter { !$0.isNaN && $0 != .greatestFiniteMagnitude }
            let side = max(0, sides.min() ?? 10)
            return CGSize(width: side, height: side)
        }
    }
}

@frozen public nonisolated struct Ellipse: BitwiseCopyable, InsettableShape, Sendable {
    public init() {}
    public nonisolated func path(in rect: CGRect) -> Path { Path(ellipseIn: rect) }
    public nonisolated func inset(by amount: CGFloat) -> some InsettableShape {
        InsetKind(shape: self, amount: amount)
    }
}

@frozen public nonisolated struct Capsule: InsettableShape, Sendable {
    public var style: RoundedCornerStyle
    public init(style: RoundedCornerStyle = .continuous) { self.style = style }
    public nonisolated func path(in rect: CGRect) -> Path {
        let radius = min(rect.width, rect.height) / 2
        // A rectangle without width or height gives its own path (capsule_path_degenerate).
        guard radius != 0, !rect.isNull else { return Path(rect) }
        var path = RoundedRectangle(cornerRadius: radius, style: style).path(in: rect)
        path.roundedBounds = rect
        return path
    }
    public nonisolated func inset(by amount: CGFloat) -> some InsettableShape {
        InsetKind(shape: self, amount: amount)
    }
}

/// A shape that insets by taking the path of an inset rectangle.
private nonisolated struct InsetKind<Base: Shape>: InsettableShape {
    let shape: Base
    let amount: CGFloat
    func path(in rect: CGRect) -> Path {
        let inset = rect.insetBy(dx: amount, dy: amount)
        return inset.isNull ? Path() : shape.path(in: inset)
    }
    func inset(by amount: CGFloat) -> some InsettableShape {
        InsetKind(shape: shape, amount: self.amount + amount)
    }
}

@frozen public struct RectangleCornerRadii: Animatable, BitwiseCopyable, Equatable, Sendable {
    public var topLeading: CGFloat
    public var bottomLeading: CGFloat
    public var bottomTrailing: CGFloat
    public var topTrailing: CGFloat
    public init(topLeading: CGFloat = 0, bottomLeading: CGFloat = 0, bottomTrailing: CGFloat = 0, topTrailing: CGFloat = 0) {
        self.topLeading = topLeading
        self.bottomLeading = bottomLeading
        self.bottomTrailing = bottomTrailing
        self.topTrailing = topTrailing
    }
}

@frozen public nonisolated struct UnevenRoundedRectangle: InsettableShape, Sendable {
    public var cornerRadii: RectangleCornerRadii
    public var style: RoundedCornerStyle
    public init(cornerRadii: RectangleCornerRadii, style: RoundedCornerStyle = .continuous) {
        self.cornerRadii = cornerRadii
        self.style = style
    }
    public init(topLeadingRadius: CGFloat = 0, bottomLeadingRadius: CGFloat = 0, bottomTrailingRadius: CGFloat = 0, topTrailingRadius: CGFloat = 0, style: RoundedCornerStyle = .continuous) {
        self.init(cornerRadii: RectangleCornerRadii(topLeading: topLeadingRadius, bottomLeading: bottomLeadingRadius,
                                                    bottomTrailing: bottomTrailingRadius, topTrailing: topTrailingRadius),
                  style: style)
    }
    public nonisolated func path(in rect: CGRect) -> Path { unevenPath(in: rect, radii: cornerRadii, style: style) }
    public nonisolated func inset(by amount: CGFloat) -> some InsettableShape {
        InsetUneven(shape: self, amount: amount)
    }
}

private nonisolated struct InsetUneven: InsettableShape {
    let shape: UnevenRoundedRectangle
    let amount: CGFloat
    func path(in rect: CGRect) -> Path {
        let inset = rect.insetBy(dx: amount, dy: amount)
        guard !inset.isNull else { return Path() }
        let radii = shape.cornerRadii
        func reduced(_ radius: CGFloat) -> CGFloat { max(0, radius - amount) }
        return unevenPath(in: inset, radii: RectangleCornerRadii(
            topLeading: reduced(radii.topLeading), bottomLeading: reduced(radii.bottomLeading),
            bottomTrailing: reduced(radii.bottomTrailing), topTrailing: reduced(radii.topTrailing)), style: shape.style)
    }
    func inset(by amount: CGFloat) -> some InsettableShape {
        InsetUneven(shape: shape, amount: self.amount + amount)
    }
}

/// The corners run bottom trailing, bottom leading, top leading, top trailing (uneven_path_*).
private nonisolated func unevenPath(in rect: CGRect, radii: RectangleCornerRadii, style: RoundedCornerStyle) -> Path {
    guard !rect.isNull else { return Path() }
    let width = rect.width, height = rect.height
    let largest = min(width, height)
    let given = [radii.bottomTrailing, radii.bottomLeading, radii.topLeading, radii.topTrailing]
        .map { min(max(0, $0), largest) }
    // Corner `index ^ 1` shares a horizontal side with it, corner `3 - index` a vertical one.
    let used = given.indices.map { index in
        min(given[index],
            max(width - given[index ^ 1], width / 2),
            max(height - given[3 - index], height / 2))
    }
    var path = Path()
    if used.allSatisfy({ $0 == 0 }) {
        path.move(to: CGPoint(x: rect.maxX, y: rect.midY))
        for corner in [CGPoint(x: rect.maxX, y: rect.maxY), CGPoint(x: rect.minX, y: rect.maxY),
                       CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY)] {
            path.elements.append(.line(to: corner))
        }
    } else {
        path.move(to: CGPoint(x: rect.maxX, y: (rect.minY + used[3] + rect.maxY - used[0]) / 2))
        let corners = [CGPoint(x: rect.maxX, y: rect.maxY), CGPoint(x: rect.minX, y: rect.maxY),
                       CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY)]
        let curves = style == .continuous ? 3 : 1
        for (index, corner) in corners.enumerated() {
            let radius = used[index]
            guard radius > 0 else {
                path.elements.append(.line(to: corner))
                path.elements += Array(repeating: .curve(to: corner, control1: corner, control2: corner), count: curves)
                continue
            }
            // Each side is shared in proportion to its two radii. The corner is that of a rounded
            // rectangle whose half sides are these shares.
            let across = width * radius / (radius + used[index ^ 1])
            let down = height * radius / (radius + used[3 - index])
            let around = CGRect(x: index == 0 || index == 3 ? corner.x - 2 * across : corner.x,
                                y: index < 2 ? corner.y - 2 * down : corner.y,
                                width: 2 * across, height: 2 * down)
            var rounded = Path()
            rounded.addRoundedRect(in: around, cornerSize: CGSize(width: radius, height: radius), style: style)
            let first = 1 + index * (curves + 1)
            path.elements += rounded.elements[first...(first + curves)]
        }
    }
    path.closeKind()
    path.roundedBounds = rect
    return path
}

extension Path {
    fileprivate mutating func closeKind() {
        elements.append(.closeSubpath)
        representation = .elements
        rectangleBounds = nil
    }
}

extension Path {
    /// An ellipse does not contain its outline (ellipse_path_containment).
    var ellipseContainment: ((CGPoint) -> Bool)? {
        guard representation == .ellipse, let rect = roundedBounds else { return nil }
        return { point in
            let x = (point.x - rect.midX) / (rect.width / 2), y = (point.y - rect.midY) / (rect.height / 2)
            return x * x + y * y < 1
        }
    }
}

public extension Path {
    init(ellipseIn rect: CGRect) {
        self.init()
        guard !rect.isNull else { return }
        let k: CGFloat = 0.5522847498307936
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let rx = rect.width / 2, ry = rect.height / 2
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: center.x + x * rx, y: center.y + y * ry) }
        elements = [
            .move(to: point(1, 0)),
            .curve(to: point(0, 1), control1: point(1, k), control2: point(k, 1)),
            .curve(to: point(-1, 0), control1: point(-k, 1), control2: point(-1, k)),
            .curve(to: point(0, -1), control1: point(-1, -k), control2: point(-k, -1)),
            .curve(to: point(1, 0), control1: point(k, -1), control2: point(1, -k)),
        ]
        closeKind()
        // The bounds are the rectangle as given, negative sizes included.
        roundedBounds = rect
        representation = .ellipse
    }
}

extension CGContext {
    /// A shape's stroke paints all that the pen covers, also where it is wider than a curve turns
    /// (pixels_stroke_border_width). Stroking a curve cancels there; stroking its chords does not.
    func unionStroke() {
        guard let chords = path?.flattened(threshold: 0.01) else { return }
        beginPath()
        addPath(chords)
    }
}

/// The outline of a stroked shape, which `stroke(style:)` gives.
private nonisolated struct StrokedShape<Base: Shape>: SizedShape {
    let shape: Base
    let style: StrokeStyle
    var viewSizing: (@MainActor (CGSize) -> CGSize)? { (shape as? any SizedShape)?.viewSizing }
    func path(in rect: CGRect) -> Path {
        guard style.lineWidth.isFinite, style.lineWidth >= 0, style.miterLimit.isFinite else {
            nashiUnimplemented("Shape.stroke(style:)")
        }
        let source = CGMutablePath()
        shape.path(in: rect).forEach { element in
            switch element {
            case .move(let p): source.move(to: p)
            case .line(let p): source.addLine(to: p)
            case .quadCurve(let p, let c): source.addQuadCurve(to: p, control: c)
            case .curve(let p, let a, let b): source.addCurve(to: p, control1: a, control2: b)
            case .closeSubpath: source.closeSubpath()
            }
        }
        let dashed = style.dash.isEmpty ? source : source.copy(dashingWithPhase: style.dashPhase, lengths: style.dash)
        let outline = dashed.copy(strokingWithWidth: style.lineWidth, lineCap: style.lineCap,
                                  lineJoin: style.lineJoin, miterLimit: style.miterLimit)
        var result = Path()
        outline.applyWithBlock { pointer in
            let element = pointer.pointee
            let points = element.points
            switch element.type {
            case .moveToPoint: result.elements.append(.move(to: points[0]))
            case .addLineToPoint: result.elements.append(.line(to: points[0]))
            case .addQuadCurveToPoint: result.elements.append(.quadCurve(to: points[1], control: points[0]))
            case .addCurveToPoint: result.elements.append(.curve(to: points[2], control1: points[0], control2: points[1]))
            case .closeSubpath: result.elements.append(.closeSubpath)
            @unknown default: nashiUnimplemented("Shape.stroke(style:)")
            }
        }
        if !result.elements.isEmpty { result.representation = .elements }
        return result
    }
}

/// A fill or stroke that takes the foreground color when it has no content.
private nonisolated struct KindPaintView<S: Shape>: View, LayoutView, InitialInputRefresh {
    let shape: S
    let content: (any ShapeStyle)?
    let operation: ShapeOperation
    var requiresInitialRefresh: Bool { true }
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let color: UIColor?
        let painted: Bool
        if let content {
            // A style that is no color has no paint and traps when drawn.
            painted = content is Color
            color = (content as? Color)?.color.map(environment.resolved)
        } else {
            painted = true
            color = foregroundPaint(environment).color
        }
        return shapeLayout(shape, engine: engine, node: node, environment: environment, revision: revision,
                           paint: painted ? ShapePaint(operation: operation, color: color) : nil, api: operation.api)
    }
}

/// A negative width draws nothing (pixels_stroke_width).
private nonisolated func strokeWidth(_ width: CGFloat) -> CGFloat { width < 0 ? 0 : width }

/// Without antialiasing the outline is filled, which is how the edges stay hard.
private nonisolated func borderView<S: InsettableShape>(_ shape: S, content: (any ShapeStyle)?, style: StrokeStyle,
                                                        antialiased: Bool) -> some View {
    let inset = shape.inset(by: style.lineWidth / 2)
    let filled = !antialiased && style.lineWidth > 0
    return Group {
        if filled {
            KindPaintView(shape: StrokedShape(shape: inset, style: style), content: content,
                          operation: .fill(FillStyle(antialiased: false)))
        } else {
            KindPaintView(shape: inset, content: content, operation: .stroke(style))
        }
    }
}

public extension Shape {
    nonisolated func fill(style: FillStyle = FillStyle()) -> some View {
        KindPaintView(shape: self, content: nil, operation: .fill(style))
    }
    nonisolated func stroke<S>(_ content: S, lineWidth: CGFloat = 1) -> some View where S : ShapeStyle {
        stroke(content, style: StrokeStyle(lineWidth: strokeWidth(lineWidth)))
    }
    nonisolated func stroke(style: StrokeStyle) -> some Shape {
        StrokedShape(shape: self, style: style)
    }
}

public extension InsettableShape {
    nonisolated func strokeBorder<S>(_ content: S, lineWidth: CGFloat = 1, antialiased: Bool = true) -> some View where S : ShapeStyle {
        borderView(self, content: content, style: StrokeStyle(lineWidth: strokeWidth(lineWidth)), antialiased: antialiased)
    }
    nonisolated func strokeBorder(lineWidth: CGFloat = 1, antialiased: Bool = true) -> some View {
        borderView(self, content: nil, style: StrokeStyle(lineWidth: strokeWidth(lineWidth)), antialiased: antialiased)
    }
    nonisolated func strokeBorder<S>(_ content: S, style: StrokeStyle, antialiased: Bool = true) -> some View where S : ShapeStyle {
        borderView(self, content: content, style: style, antialiased: antialiased)
    }
    nonisolated func strokeBorder(style: StrokeStyle, antialiased: Bool = true) -> some View {
        borderView(self, content: nil, style: style, antialiased: antialiased)
    }
}
