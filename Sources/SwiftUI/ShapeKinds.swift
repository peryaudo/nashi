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
    init(roundedRect rect: CGRect, cornerSize: CGSize, style: RoundedCornerStyle = .continuous) {
        self.init()
        addRoundedRect(in: rect, cornerSize: cornerSize, style: style)
    }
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

extension StrokeStyle {
    /// Whether the phase and the lengths, with their period, are numbers, as `CGContext.setLineDash` asks.
    fileprivate var hasFiniteDashes: Bool {
        dash.isEmpty || dashPhase.isFinite && dash.allSatisfy(\.isFinite) && (dash.reduce(0) { $0 + abs($1) } * 2).isFinite
    }
    /// A pattern with a negative length or with no length above zero is none to `setLineDash`.
    fileprivate var hasDashPattern: Bool { dash.allSatisfy { $0 >= 0 } && dash.contains { $0 > 0 } }
    /// Whether no dash length and not the phase is NaN or infinite.
    fileprivate var hasNumberDashes: Bool { dash.isEmpty || dashPhase.isFinite && dash.allSatisfy(\.isFinite) }
}

extension Path {
    /// The dashes of the style's pattern, or the path itself without one.
    fileprivate func dashed(_ style: StrokeStyle) -> Path {
        guard style.hasDashPattern else { return self }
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
        guard style.hasFiniteDashes else { nashiUnimplemented("CGContext.setLineDash(phase:lengths:)") }
        beginPath()
        addPath(shape.dashed(style).cgPathElements.flattened(threshold: 0.01))
    }
}

extension CGPath {
    fileprivate var pathElements: [Path.Element] {
        var elements: [Path.Element] = []
        applyWithBlock { pointer in
            let element = pointer.pointee
            let points = element.points
            switch element.type {
            case .moveToPoint: elements.append(.move(to: points[0]))
            case .addLineToPoint: elements.append(.line(to: points[0]))
            case .addQuadCurveToPoint: elements.append(.quadCurve(to: points[1], control: points[0]))
            case .addCurveToPoint: elements.append(.curve(to: points[2], control1: points[0], control2: points[1]))
            case .closeSubpath: elements.append(.closeSubpath)
            @unknown default: nashiUnimplemented("Shape.stroke(style:)")
            }
        }
        return elements
    }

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

extension Path {
    /// Whether every point of the path is a number. A `CGPath` built of it holds only those.
    fileprivate var hasFiniteElements: Bool {
        elements.allSatisfy { element in
            let points: [CGPoint] = switch element {
            case .move(let p), .line(let p): [p]
            case .quadCurve(let p, let c): [p, c]
            case .curve(let p, let a, let b): [p, a, b]
            case .closeSubpath: []
            }
            return points.allSatisfy { $0.x.isFinite && $0.y.isFinite }
        }
    }
}

extension Path {
    /// The points at which the pen leaves a whole disc: the ends of open subpaths under a round cap,
    /// and the corners under a round join.
    fileprivate func discCenters(cap: CGLineCap, join: CGLineJoin) -> [CGPoint] {
        var centers: [CGPoint] = []
        var points: [CGPoint] = []
        func end(closed: Bool) {
            if closed {
                if join == .round { centers += points }
            } else if let first = points.first, let last = points.last {
                if cap == .round { centers += [first, last] }
                if join == .round { centers += points.dropFirst().dropLast() }
            }
            points = []
        }
        for element in elements {
            switch element {
            case .move(let p): end(closed: false); points = [p]
            case .line(let p), .quadCurve(let p, _), .curve(let p, _, _): points.append(p)
            case .closeSubpath: end(closed: true)
            }
        }
        end(closed: false)
        return centers
    }

    /// The bounds of each curve of the path alone.
    fileprivate var curveBoxes: [CGRect] {
        var boxes: [CGRect] = []
        var current = CGPoint.zero, start = CGPoint.zero
        for element in elements {
            switch element {
            case .move(let p): current = p; start = p
            case .line(let p): current = p
            case .quadCurve(let p, _), .curve(let p, _, _):
                var curve = Path()
                curve.elements = [.move(to: current), element]
                curve.representation = .elements
                boxes.append(curve.boundingRect)
                current = p
            case .closeSubpath: current = start
            }
        }
        return boxes
    }
}

/// A stroked shape, whose fill is drawn as the stroke: a pen wider than a curve covers what the
/// nonzero and even-odd rules leave out of the outline (pixels_stroked_style).
nonisolated protocol StrokeDrawnShape {
    var style: StrokeStyle { get }
    /// Whether the traced path is one convex contour.
    var tracesConvex: Bool { get }
    func traced(in rect: CGRect) -> Path
}

/// The path and paint that draw a stroked shape's antialiased fill, or nil where the fill of its
/// outline paints the same or the drawing is no antialiased fill.
internal func strokeDrawing(of shape: any Shape, in rect: CGRect, paint: ShapePaint) -> (Path, ShapePaint)? {
    // With a style that is not finite the outline is filled, which draws nothing where it has no numbers.
    guard case .fill(let fill) = paint.operation, fill.isAntialiased,
          let stroked = shape as? any StrokeDrawnShape, stroked.style.lineWidth.isFinite,
          stroked.style.miterLimit.isFinite, stroked.style.hasNumberDashes else { return nil }
    let traced = stroked.traced(in: rect)
    let path = traced.drawnOutline
    guard path.hasFiniteElements else { return nil }
    let half = stroked.style.lineWidth / 2
    // The outline of `path(in:)` is not the one of what is drawn of a continuous corner, which is
    // offset in its place where the pen is narrower than every turn.
    if !path.turns(within: half) {
        return path == traced ? nil : (path.strokeChords(stroked.style), paint)
    }
    // A solid pen as wide as a convex shape leaves no hole, so the outer contour alone is filled,
    // which costs far less to rasterize than the chords below.
    let bounds = path.boundingRect
    if stroked.tracesConvex && stroked.style.dash.isEmpty && half >= min(bounds.width, bounds.height) / 2 {
        return (shape.path(in: rect).largestContour, paint)
    }
    var style = stroked.style
    // The painted image is as large as the miter limit lets a join reach. No join is longer
    // than the longest one there is, so that limit paints the same.
    style.miterLimit = min(style.miterLimit, path.longestMiter(dashedBy: style))
    return (path, paint.with(.stroke(style)))
}

/// The path and paint of a `.stroke`, at less cost. The offset of the drawn outline of a continuous
/// corner is filled where the pen is narrower than every turn, which costs far less to rasterize than
/// the chords of a stroke, and any other stroke takes a picture no larger than its joins need.
internal func cheaperStroke(of path: Path, continuous: Bool, paint: ShapePaint) -> (Path, ShapePaint) {
    guard case .stroke(var style) = paint.operation, style.lineWidth > 0, style.lineWidth.isFinite,
          style.miterLimit.isFinite, style.hasFiniteDashes, path.hasFiniteElements else { return (path, paint) }
    if continuous && style.dash.isEmpty && !path.turns(within: style.lineWidth / 2) {
        return (path.strokeChords(style), paint.with(.fill(FillStyle())))
    }
    style.miterLimit = min(style.miterLimit, path.longestMiter(dashedBy: style))
    return (path, paint.with(.stroke(style)))
}

extension ShapePaint {
    fileprivate func with(_ operation: ShapeOperation) -> ShapePaint {
        ShapePaint(operation: operation, color: color, gradient: gradient, mapping: mapping)
    }
}

extension Path {
    /// The offset of the chords that `takeShapeStroke` would stroke, so that the fill keeps the
    /// stroke's edges. A fill of curves is rasterized on a grid sixteen times as fine as one of lines.
    fileprivate func strokeChords(_ style: StrokeStyle) -> Path {
        var result = Path()
        let chords = dashed(style).cgPathElements.flattened(threshold: 0.01)
        result.elements = chords.copy(strokingWithWidth: style.lineWidth, lineCap: style.lineCap,
                                      lineJoin: style.lineJoin, miterLimit: style.miterLimit).pathElements
        if !result.elements.isEmpty { result.representation = .elements }
        return result
    }

    /// The outline of a stroke of the path with the style's pen and dashes. Its representation is
    /// that of elements.
    fileprivate func strokeOutline(_ style: StrokeStyle) -> Path {
        var result = Path()
        result.elements = (style.hasNumberDashes ? dashed(style) : self).penOutline(style).pathElements
        if !result.elements.isEmpty { result.representation = .elements }
        return result
    }

    /// The outline of a solid stroke of the path with the style's pen.
    fileprivate func penOutline(_ style: StrokeStyle) -> CGPath {
        cgPathElements.copy(strokingWithWidth: style.lineWidth, lineCap: style.lineCap,
                            lineJoin: style.lineJoin, miterLimit: style.miterLimit)
    }

    /// Whether a curve turns with a radius below `radius`, sampled along each curve.
    fileprivate func turns(within radius: CGFloat) -> Bool {
        var current = CGPoint.zero, sharper = false
        cgPathElements.applyWithBlock { pointer in
            let p = pointer.pointee.points
            let points: [CGPoint]
            switch pointer.pointee.type {
            case .moveToPoint, .addLineToPoint: current = p[0]; return
            case .addQuadCurveToPoint:
                // The same curve as a cubic.
                func toward(_ end: CGPoint) -> CGPoint {
                    CGPoint(x: end.x / 3 + p[0].x * (2 / 3), y: end.y / 3 + p[0].y * (2 / 3))
                }
                points = [current, toward(current), toward(p[1]), p[1]]
            case .addCurveToPoint: points = [current, p[0], p[1], p[2]]
            default: return
            }
            current = points[3]
            func difference(_ i: Int) -> CGVector {
                CGVector(dx: points[i + 1].x - points[i].x, dy: points[i + 1].y - points[i].y)
            }
            let a = difference(0), b = difference(1), c = difference(2)
            for step in 0...8 {
                let t = CGFloat(step) / 8, u = 1 - t
                let dx = 3 * (u * u * a.dx + 2 * u * t * b.dx + t * t * c.dx)
                let dy = 3 * (u * u * a.dy + 2 * u * t * b.dy + t * t * c.dy)
                let ex = 6 * (u * (b.dx - a.dx) + t * (c.dx - b.dx))
                let ey = 6 * (u * (b.dy - a.dy) + t * (c.dy - b.dy))
                let speed = hypot(dx, dy), turn = abs(dx * ey - dy * ex)
                if speed * speed * speed < radius * turn { sharper = true }
            }
        }
        return sharper
    }

    /// The contour with the largest bounds.
    fileprivate var largestContour: Path {
        var contours: [Path] = []
        for element in elements {
            if case .move = element { contours.append(Path()) }
            guard !contours.isEmpty else { continue }
            contours[contours.count - 1].elements.append(element)
            contours[contours.count - 1].representation = .elements
        }
        func area(_ path: Path) -> CGFloat { path.boundingRect.width * path.boundingRect.height }
        return contours.max { area($0) < area($1) } ?? Path()
    }

    /// The longest miter of the chords a stroke traces, in line widths, with a margin for rounding.
    fileprivate func longestMiter(dashedBy style: StrokeStyle) -> CGFloat {
        var longest: CGFloat = 1
        var current = CGPoint.zero, start = CGPoint.zero
        var first: CGVector?, last: CGVector?
        func join(_ u: CGVector?, _ v: CGVector?) {
            guard let u, let v else { return }
            let half = (1 + u.dx * v.dx + u.dy * v.dy) / 2
            longest = max(longest, half > 0 ? 1.001 / half.squareRoot() : .infinity)
        }
        func edge(to end: CGPoint) {
            let length = hypot(end.x - current.x, end.y - current.y)
            guard length > 0 else { return }
            let direction = CGVector(dx: (end.x - current.x) / length, dy: (end.y - current.y) / length)
            join(last, direction)
            if first == nil { first = direction }
            last = direction
            current = end
        }
        dashed(style).cgPathElements.flattened(threshold: 0.01).applyWithBlock { pointer in
            switch pointer.pointee.type {
            case .moveToPoint:
                current = pointer.pointee.points[0]
                start = current
                first = nil
                last = nil
            case .addLineToPoint: edge(to: pointer.pointee.points[0])
            case .closeSubpath:
                edge(to: start)
                join(last, first)
                first = nil
                last = nil
            default: break
            }
        }
        return longest
    }
}

/// The outline of a stroked shape, which `stroke(style:)` gives.
nonisolated struct StrokedShape<Base: Shape>: SizedShape, StrokeDrawnShape {
    let shape: Base
    let style: StrokeStyle
    var tracesConvex: Bool {
        shape is any SizedShape && !(shape is any StrokeDrawnShape) && !(shape is any PartialShape)
    }
    func traced(in rect: CGRect) -> Path { shape.path(in: rect) }
    var viewSizing: (@MainActor (CGSize) -> CGSize)? { (shape as? any SizedShape)?.viewSizing }
    func path(in rect: CGRect) -> Path {
        let path = shape.path(in: rect)
        // Points or a width that are not finite have no outline, so that nothing is drawn: the stroker would
        // join the finite points of a path around those that are not numbers. Such dashes are none.
        guard path.hasFiniteElements && style.lineWidth.isFinite else { return Path() }
        let refused = style.hasNumberDashes && !style.dash.isEmpty && !(style.hasFiniteDashes && style.hasDashPattern)
        guard path.isEmpty || style.lineWidth >= 0 && !refused else { nashiUnimplemented("Shape.stroke(style:)") }
        var result = path.strokeOutline(style)
        if !result.elements.isEmpty {
            result.representation = .stroked
            // The bounds hold the outline without dashes, miters included, and the box of each curve grown
            // by half the width (stroked_style_dashed_path, stroked_style_rectangle_path). A round cap or join
            // counts as its whole disc, and a pen without width has no bounds where it spans no area (SwiftUI/PathBuilding stroked_lines,
            // stroked_curves).
            let half = style.lineWidth / 2
            let discs = path.discCenters(cap: style.lineCap, join: style.lineJoin)
                .map { CGRect(origin: $0, size: .zero) }
            // The discs stand for the round caps and joins.
            var unbrokenStyle = style
            if style.lineCap == .round { unbrokenStyle.lineCap = .butt }
            if style.lineJoin == .round { unbrokenStyle.lineJoin = .bevel }
            let unbroken = path.penOutline(unbrokenStyle).boundingBoxOfPath
            let box = (path.curveBoxes + discs).reduce(unbroken) { $0.union($1.insetBy(dx: -half, dy: -half)) }
            result.roundedBounds = half == 0 && (box.width == 0 || box.height == 0) ? .null : box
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
        let paint: ShapePaint?
        if let content {
            // A style that has no drawing has no paint and traps when drawn.
            paint = shapePaint(content, operation: operation, environment: environment)
        } else {
            let foreground = foregroundPaint(environment)
            paint = ShapePaint(operation: operation, color: foreground.color, gradient: foreground.gradient)
        }
        return shapeLayout(shape, engine: engine, node: node, environment: environment, revision: revision,
                           paint: paint, api: operation.api)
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
