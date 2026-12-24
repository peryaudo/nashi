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
        guard !rect.isNull else { return Path() }
        guard radius != 0 else { return Path(rect) }
        // With a coordinate that is not finite the corners are laid out one by one (*_input_paths).
        if ![rect.origin.x, rect.origin.y, rect.width, rect.height].allSatisfy(\.isFinite) {
            let each = rect.width.isNaN || rect.height.isNaN ? .nan : radius
            return unevenPath(in: rect, radii: RectangleCornerRadii(topLeading: each, bottomLeading: each,
                                                                    bottomTrailing: each, topTrailing: each),
                              style: style, representation: .rounded)
        }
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
/// A width or height that is NaN places the far edge at the near one and limits no radius, and a
/// radius that is NaN stays so (nan_input_paths). An infinite radius is limited as a large one.
private nonisolated func unevenPath(in rect: CGRect, radii: RectangleCornerRadii, style: RoundedCornerStyle,
                                    representation: Path.Representation = .elements) -> Path {
    guard !rect.isNull else { return Path() }
    let width = rect.width.isNaN ? .infinity : rect.width, height = rect.height.isNaN ? .infinity : rect.height
    let minX = rect.minX, minY = rect.minY
    let maxX = rect.width.isNaN ? minX : rect.maxX, maxY = rect.height.isNaN ? minY : rect.maxY
    let largest = CGFloat.minimum(width, height)
    let given = [radii.bottomTrailing, radii.bottomLeading, radii.topLeading, radii.topTrailing]
        .map { $0.isNaN ? $0 : min(max(0, $0), largest) }
    // Corner `index ^ 1` shares a horizontal side with it, corner `3 - index` a vertical one.
    let used = given.indices.map { index in
        given[index].isNaN ? given[index] :
            min(given[index],
                CGFloat.maximum(width - given[index ^ 1], width / 2),
                CGFloat.maximum(height - given[3 - index], height / 2))
    }
    let corners = [CGPoint(x: maxX, y: maxY), CGPoint(x: minX, y: maxY),
                   CGPoint(x: minX, y: minY), CGPoint(x: maxX, y: minY)]
    var path = Path()
    if used.allSatisfy({ $0 == 0 }) {
        path.elements.append(.move(to: CGPoint(x: maxX, y: (minY + maxY) / 2)))
        path.elements += corners.map { .line(to: $0) }
    } else {
        path.elements.append(.move(to: CGPoint(x: maxX, y: (minY + used[3] + maxY - used[0]) / 2)))
        for (index, corner) in corners.enumerated() {
            // Each side is shared in proportion to its two radii.
            func share(_ side: CGFloat, _ neighbor: CGFloat) -> CGFloat {
                let radius = used[index]
                let part = side * radius / (radius + (neighbor.isNaN ? 0 : neighbor))
                // More than any corner takes, where the side does not limit it.
                return part.isFinite ? part : 2 * radius
            }
            let points = cornerOffsets(radius: used[index], across: share(width, used[index ^ 1]),
                                       down: share(height, used[3 - index]), fromVertical: index % 2 == 0, style: style)
                .map { offset in
                    CGPoint(x: corner.x + (index == 0 || index == 3 ? -offset.x : offset.x),
                            y: corner.y + (index < 2 ? -offset.y : offset.y))
                }
            path.elements.append(.line(to: points[0]))
            for i in stride(from: 1, to: points.count, by: 3) {
                path.elements.append(.curve(to: points[i + 2], control1: points[i], control2: points[i + 1]))
            }
        }
    }
    path.closeKind()
    path.representation = representation
    path.roundedBounds = rect
    return path
}

/// The points of one corner as distances from it, along the horizontal and the vertical side. They
/// are those of the top leading corner of a rounded rectangle whose half sides are the two shares.
/// A corner that runs from the horizontal side first has the two distances exchanged.
private nonisolated func cornerOffsets(radius: CGFloat, across: CGFloat, down: CGFloat, fromVertical: Bool,
                                       style: RoundedCornerStyle) -> [CGPoint] {
    let curves = style == .continuous ? 3 : 1
    guard radius != 0 else { return Array(repeating: .zero, count: 1 + 3 * curves) }
    let size = radius.isNaN ? 1 : radius
    let first = radius.isNaN ? 2 : fromVertical ? across : down
    let second = radius.isNaN ? 2 : fromVertical ? down : across
    var rounded = Path()
    rounded.addRoundedRect(in: CGRect(x: 0, y: 0, width: 2 * first, height: 2 * second),
                           cornerSize: CGSize(width: size, height: size), style: style)
    let start = 1 + 2 * (curves + 1)
    let points = rounded.elements[start...(start + curves)].flatMap { element -> [CGPoint] in
        switch element {
        case .line(let p): [p]
        case .curve(let p, let a, let b): [a, b, p]
        default: []
        }
    }
    return points.map { point in
        let offset = radius.isNaN ? CGPoint(x: point.x == 0 ? 0 : CGFloat.nan, y: point.y == 0 ? 0 : CGFloat.nan) : point
        return fromVertical ? offset : CGPoint(x: offset.y, y: offset.x)
    }
}

extension Path {
    fileprivate mutating func closeKind() {
        elements.append(.closeSubpath)
        representation = .elements
        rectangleBounds = nil
    }
}

extension Path {
    /// A rounded corner's path that starts at no finite point has no current point (*_input_paths).
    var startsNowhere: Bool {
        guard roundedBounds != nil, representation != .ellipse, case .move(let p) = elements.first else { return false }
        return !(p.x.isFinite && p.y.isFinite)
    }

    /// The containment of the paths that do not answer as their elements alone would.
    func kindContainment(_ point: CGPoint, evenOdd: Bool) -> Bool? {
        switch representation {
        case .ellipse:
            // An ellipse does not contain its outline (ellipse_path_containment).
            guard let rect = roundedBounds else { return nil }
            let x = (point.x - rect.midX) / (rect.width / 2), y = (point.y - rect.midY) / (rect.height / 2)
            return x * x + y * y < 1
        case .stroked, .elements:
            // At the height of an element's end an edge counts at both its ends
            // (stroked_style_circle_path, ellipse_path_containment).
            let joint = elements.contains {
                switch $0 {
                case .move(let p), .line(let p), .quadCurve(let p, _), .curve(let p, _, _): p.y == point.y
                case .closeSubpath: false
                }
            }
            guard joint, cgPathElements.hasFinitePoints else { return nil }
            let bounds = boundingRect
            guard point.x >= bounds.minX && point.x <= bounds.maxX else { return false }
            var start = CGPoint.zero, current = CGPoint.zero, winding = 0
            func edge(to end: CGPoint) {
                let a = current, b = end
                current = end
                guard a.y != b.y, point.y >= min(a.y, b.y), point.y <= max(a.y, b.y),
                      a.x + (b.x - a.x) * (point.y - a.y) / (b.y - a.y) > point.x else { return }
                winding += a.y < b.y ? 1 : -1
            }
            cgPathElements.flattened(threshold: 0.001).applyWithBlock { pointer in
                switch pointer.pointee.type {
                case .moveToPoint:
                    edge(to: start)
                    current = pointer.pointee.points[0]
                    start = current
                case .addLineToPoint: edge(to: pointer.pointee.points[0])
                case .closeSubpath: edge(to: start)
                default: break
                }
            }
            edge(to: start)
            return evenOdd ? winding % 2 != 0 : winding != 0
        default:
            return nil
        }
    }

    fileprivate var cgPathElements: CGMutablePath {
        let path = CGMutablePath()
        for element in elements {
            switch element {
            case .move(let p): path.move(to: p)
            case .line(let p): path.addLine(to: p)
            case .quadCurve(let p, let c): path.addQuadCurve(to: p, control: c)
            case .curve(let p, let a, let b): path.addCurve(to: p, control1: a, control2: b)
            case .closeSubpath: path.closeSubpath()
            }
        }
        return path
    }
}

public extension Path {
    mutating func closeSubpath() {
        guard let last = elements.last, last != .closeSubpath else { nashiUnimplemented("Path.closeSubpath()") }
        closeKind()
        roundedBounds = nil
    }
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

// Defined in CoreGraphics/ShapeDashes.swift.
@_silgen_name("_NashiSwiftUIPathDashes")
private func nashiSwiftUIPathDashes(_ commands: [(UInt8, [CGPoint])], _ lengths: [CGFloat],
                                    _ phase: CGFloat) -> [(UInt8, [CGPoint])]

extension Path {
    /// The dashes of the style's pattern, or the path itself without one.
    fileprivate func dashed(_ style: StrokeStyle) -> Path {
        guard !style.dash.isEmpty else { return self }
        var result = Path()
        result.elements = nashiSwiftUIPathDashes(geometryCommands, style.dash, style.dashPhase).map { kind, p in
            switch kind {
            case 0: .move(to: p[0])
            case 1: .line(to: p[0])
            case 2: .quadCurve(to: p[1], control: p[0])
            case 3: .curve(to: p[2], control1: p[0], control2: p[1])
            default: .closeSubpath
            }
        }
        if !result.elements.isEmpty { result.representation = .elements }
        return result
    }
}

extension CGContext {
    /// Puts in place of the context's path what a shape's stroke traces. The dashes are the shape's.
    /// The curves become chords, since a stroke paints all that the pen covers also where it is wider
    /// than a curve turns (pixels_stroke_border_width), and stroking a curve cancels there.
    func takeShapeStroke(of shape: Path, style: StrokeStyle) {
        beginPath()
        addPath(shape.dashed(style).cgPathElements.flattened(threshold: 0.01))
    }
}

extension CGPath {
    fileprivate var hasFinitePoints: Bool {
        var finite = true
        applyWithBlock { pointer in
            let count = switch pointer.pointee.type {
            case .moveToPoint, .addLineToPoint: 1
            case .addQuadCurveToPoint: 2
            case .addCurveToPoint: 3
            default: 0
            }
            for index in 0..<count where !(pointer.pointee.points[index].x.isFinite && pointer.pointee.points[index].y.isFinite) {
                finite = false
            }
        }
        return finite
    }
}

/// The outline of a stroked shape, which `stroke(style:)` gives.
private nonisolated struct StrokedShape<Base: Shape>: SizedShape {
    let shape: Base
    let style: StrokeStyle
    var viewSizing: (@MainActor (CGSize) -> CGSize)? { (shape as? any SizedShape)?.viewSizing }
    func path(in rect: CGRect) -> Path {
        let path = shape.path(in: rect)
        // The outline of a path or width that is not finite is not Core Graphics' stroker's.
        let finite = path.cgPathElements.hasFinitePoints && style.lineWidth.isFinite
        guard path.isEmpty || finite && style.lineWidth >= 0 && style.miterLimit.isFinite else {
            nashiUnimplemented("Shape.stroke(style:)")
        }
        func outline(of path: Path) -> CGPath {
            path.cgPathElements.copy(strokingWithWidth: style.lineWidth, lineCap: style.lineCap,
                                     lineJoin: style.lineJoin, miterLimit: style.miterLimit)
        }
        var result = Path()
        outline(of: path.dashed(style)).applyWithBlock { pointer in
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
        if !result.elements.isEmpty {
            result.representation = .stroked
            // The bounds hold the path's grown by half the width and the outline without dashes, miters
            // included (stroked_style_dashed_path, stroked_style_rectangle_path).
            result.roundedBounds = path.boundingRect.insetBy(dx: -style.lineWidth / 2, dy: -style.lineWidth / 2)
                .union(outline(of: path).boundingBoxOfPath)
        }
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
