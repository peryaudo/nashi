// SPDX-License-Identifier: Apache-2.0

// Building, transforming, stroking and trimming paths: docs/spec/SwiftUI/PathBuilding.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

private func isFinite(_ points: CGPoint...) -> Bool { points.allSatisfy { $0.x.isFinite && $0.y.isFinite } }

/// The oracle's arcs take their angles in single precision (arc_start, arc_full_turns).
private func singlePrecision(_ angle: Angle) -> CGFloat { CGFloat(Float(angle.radians)) }

public extension Path {
    mutating func addLines(_ lines: [CGPoint]) {
        guard let first = lines.first else { return }
        move(to: first)
        for point in lines.dropFirst() { addLine(to: point) }
    }
    /// On an empty path the curve is the only element (curve_empty_path).
    mutating func addCurve(to end: CGPoint, control1: CGPoint, control2: CGPoint) {
        guard isFinite(end, control1, control2) else { nashiUnimplemented("Path.addCurve(to:control1:control2:)") }
        append(.curve(to: end, control1: control1, control2: control2))
    }
    mutating func addQuadCurve(to end: CGPoint, control: CGPoint) {
        guard isFinite(end, control) else { nashiUnimplemented("Path.addQuadCurve(to:control:)") }
        append(.quadCurve(to: end, control: control))
    }
    mutating func addArc(center: CGPoint, radius: CGFloat, startAngle: Angle, endAngle: Angle, clockwise: Bool,
                         transform: CGAffineTransform = .identity) {
        let api = "Path.addArc(center:radius:startAngle:endAngle:clockwise:transform:)"
        let start = singlePrecision(startAngle), end = singlePrecision(endAngle)
        var delta = end - start
        guard delta.isFinite else { nashiUnimplemented(api) }
        // A sweep against the asked direction wraps into it. Whole turns leave one turn or, where the
        // angles' rounding falls short of them, nothing (arc_full_turns).
        if clockwise ? delta > 0 : delta < 0 {
            delta = delta.truncatingRemainder(dividingBy: 2 * .pi)
            if clockwise && delta > 0 { delta -= 2 * .pi }
            if !clockwise && delta <= 0 { delta += 2 * .pi }
        }
        // Asked from 0 to 2 pi as a subpath of its own, the circle is closed (arc_full_turns).
        let closes = (elements.isEmpty || elements.last == .closeSubpath) && start == 0 && end == CGFloat(Float(2 * CGFloat.pi))
        appendArc(center: center, radius: radius, start: start, delta: delta, transform: transform, api: api)
        if closes { append(.closeSubpath) }
    }
    mutating func addRelativeArc(center: CGPoint, radius: CGFloat, startAngle: Angle, delta: Angle,
                                 transform: CGAffineTransform = .identity) {
        appendArc(center: center, radius: radius, start: singlePrecision(startAngle), delta: singlePrecision(delta),
                  transform: transform, api: "Path.addRelativeArc(center:radius:startAngle:delta:transform:)")
    }
    mutating func addArc(tangent1End: CGPoint, tangent2End: CGPoint, radius: CGFloat,
                         transform: CGAffineTransform = .identity) {
        // On an empty path and after a close the arc starts from the origin (tangent_empty_path,
        // tangent_degenerate).
        let current = elements.last == .closeSubpath ? .zero : currentPoint ?? .zero
        guard isFinite(current, tangent1End, tangent2End) && radius.isFinite && transform.hasNumbers else {
            nashiUnimplemented("Path.addArc(tangent1End:tangent2End:radius:transform:)")
        }
        let arc = CGMutablePath()
        arc.move(to: current)
        arc.addArc(tangent1End: tangent1End, tangent2End: tangent2End, radius: radius, transform: transform)
        appendJoined(Array(Path.elements(of: arc).dropFirst()))
    }
    mutating func addEllipse(in rect: CGRect, transform: CGAffineTransform = .identity) {
        guard !rect.isNull else { return }
        // Without rotation or shear the rectangle is transformed, not the curves (ellipse_transformed).
        if transform.b == 0 && transform.c == 0 {
            addPath(Path(ellipseIn: rect.applying(transform)))
        } else {
            addPath(Path(ellipseIn: rect.standardized), transform: transform)
        }
    }
    mutating func addRects(_ rects: [CGRect], transform: CGAffineTransform = .identity) {
        for rect in rects { addRect(rect, transform: transform) }
    }
    mutating func addPath(_ path: Path, transform: CGAffineTransform = .identity) {
        guard !path.elements.isEmpty else { return }
        let added = path.applying(transform)
        guard !elements.isEmpty else {
            self = added
            return
        }
        for element in added.elements { append(element) }
    }
    func applying(_ transform: CGAffineTransform) -> Path {
        guard transform != .identity else { return self }
        let axisAligned = transform.b == 0 && transform.c == 0
        let upright = axisAligned && transform.a > 0 && transform.d > 0
        // A rounded rectangle that is moved or scaled upright is built anew, its corners limited by
        // the new sides (offset_elements, derived_bounds).
        if upright && representation == .rounded, let corners = roundedCorners {
            return Path {
                $0.addRoundedRect(in: corners.rect.applying(transform),
                                  cornerSize: CGSize(width: corners.radii.width * transform.a,
                                                     height: corners.radii.height * transform.d),
                                  style: corners.style)
            }
        }
        var result = self
        result.elements = elements.map {
            switch $0 {
            case .move(let p): .move(to: p.applying(transform))
            case .line(let p): .line(to: p.applying(transform))
            case .quadCurve(let p, let c): .quadCurve(to: p.applying(transform), control: c.applying(transform))
            case .curve(let p, let a, let b):
                .curve(to: p.applying(transform), control1: a.applying(transform), control2: b.applying(transform))
            case .closeSubpath: .closeSubpath
            }
        }
        // A shape's box is transformed, not the box of its curves (derived_bounds, ellipse_transformed).
        let box = (rectangleBounds ?? roundedBounds)?.applying(transform)
        result.roundedCorners = nil
        result.rectangleBounds = representation == .rectangle && upright ? box : nil
        result.roundedBounds = result.rectangleBounds == nil ? box : nil
        if !(representation == .rectangle ? upright : axisAligned) && !elements.isEmpty {
            result.representation = .elements
        }
        return result
    }
    func offsetBy(dx: CGFloat, dy: CGFloat) -> Path { applying(CGAffineTransform(translationX: dx, y: dy)) }
    func strokedPath(_ style: StrokeStyle) -> Path { StrokedShape(shape: self, style: style).path(in: .zero) }
    func trimmedPath(from: CGFloat, to: CGFloat) -> Path {
        // Reversed, equal and NaN fractions leave nothing (trim_fractions, trim_nan_fraction).
        guard from < to, !elements.isEmpty else { return Path() }
        if from <= 0 && to >= 1 { return self }
        var result = Path()
        if max(0, from) < min(1, to) {
            guard elements.allSatisfy({ $0.points.allSatisfy { isFinite($0) } }) else {
                nashiUnimplemented("Path.trimmedPath(from:to:)")
            }
            result.elements = PathTrim(elements).piece(from: Float(max(0, from)), to: Float(min(1, to)))
        }
        // Fractions that keep no part still give a path that is not empty (trim_fractions).
        result.representation = result.elements.isEmpty ? .trimmedAway : .elements
        return result
    }
}

private extension CGAffineTransform {
    var hasNumbers: Bool { [a, b, c, d, tx, ty].allSatisfy(\.isFinite) }
}

private extension Path {
    static func elements(of path: CGPath) -> [Element] {
        var result: [Element] = []
        path.applyWithBlock { pointer in
            let points = pointer.pointee.points
            switch pointer.pointee.type {
            case .moveToPoint: result.append(.move(to: points[0]))
            case .addLineToPoint: result.append(.line(to: points[0]))
            case .addQuadCurveToPoint: result.append(.quadCurve(to: points[1], control: points[0]))
            case .addCurveToPoint: result.append(.curve(to: points[2], control1: points[0], control2: points[1]))
            case .closeSubpath: result.append(.closeSubpath)
            @unknown default: nashiUnimplemented("Path.addArc")
            }
        }
        return result
    }

    mutating func appendArc(center: CGPoint, radius: CGFloat, start: CGFloat, delta: CGFloat,
                            transform: CGAffineTransform, api: String) {
        guard isFinite(center) && radius.isFinite && start.isFinite && delta.isFinite && transform.hasNumbers else {
            nashiUnimplemented(api)
        }
        // A sweep that single precision puts beside whole quarter turns has no further curve (arc_sweeps).
        let quarters = (delta / (.pi / 2)).rounded() * (.pi / 2)
        let arc = CGMutablePath()
        arc.addRelativeArc(center: center, radius: radius, startAngle: start,
                           delta: abs(delta - quarters) < 1e-6 ? quarters : delta, transform: transform)
        appendJoined(Path.elements(of: arc))
    }

    /// Adds an arc, whose first element goes to its start: by a line on an open subpath, else by a
    /// move (arc_start, add_after_shape, tangent_empty_path).
    mutating func appendJoined(_ arc: [Element]) {
        guard let first = arc.first, let start = first.points.first else { return }
        let open = !elements.isEmpty && elements.last != .closeSubpath
        append(open ? .line(to: start) : .move(to: start))
        for element in arc.dropFirst() { append(element) }
    }
}

private extension Path.Element {
    /// The end point first.
    var points: [CGPoint] {
        switch self {
        case .move(let p), .line(let p): [p]
        case .quadCurve(let p, let c): [p, c]
        case .curve(let p, let a, let b): [p, a, b]
        case .closeSubpath: []
        }
    }
}

/// The part of a path between two fractions of its length. The oracle's figures are those of single
/// precision, with a curve measured by chords at equal parameter steps (trim_measure, trim_curve_pieces).
private struct PathTrim {
    private typealias Point = SIMD2<Float>

    private struct Segment {
        /// The control points, the ends included.
        let points: [Point]
        /// The element of the path, or nil for the edge a close draws.
        let element: Path.Element?
        let chords: [Float]
        var length: Float { chords.reduce(0, +) }

        init(_ points: [Point], _ element: Path.Element?) {
            self.points = points
            self.element = element
            let cubic = Segment.cubic(points)
            var count = 1
            if points.count > 2 {
                // The largest second difference of each coordinate on its own (shape_trim_path).
                let bend = (2..<points.count).reduce(Point.zero) {
                    pointwiseMax($0, Segment.absolute(points[$1] - 2 * points[$1 - 1] + points[$1 - 2]))
                }
                let steps = (Segment.magnitude(bend) * (points.count == 4 ? 1.5 : 0.5)).squareRoot().rounded(.up)
                guard steps <= 131_072 else { nashiUnimplemented("Path.trimmedPath(from:to:)") }
                count = max(1, Int(steps))
            }
            var previous = points[0]
            chords = (1...count).map { step in
                let next = step == count ? points[points.count - 1] : Segment.value(cubic, Float(step) / Float(count))
                defer { previous = next }
                return Segment.magnitude(next - previous)
            }
        }

        static func magnitude(_ p: Point) -> Float { (p * p).sum().squareRoot() }

        static func absolute(_ p: Point) -> Point { Point(abs(p.x), abs(p.y)) }

        static func cubic(_ p: [Point]) -> [Point] {
            switch p.count {
            case 2: [p[0], p[0] + (p[1] - p[0]) / 3, p[1] + (p[0] - p[1]) / 3, p[1]]
            case 3: [p[0], p[0] + (p[1] - p[0]) * 2 / 3, p[2] + (p[1] - p[2]) * 2 / 3, p[2]]
            default: p
            }
        }

        /// The blossom of a cubic, whose values at the two ends of a range are its control points.
        static func blossom(_ p: [Point], _ a: Float, _ b: Float, _ c: Float) -> Point {
            func mix(_ u: Point, _ v: Point, _ t: Float) -> Point { u * (1 - t) + v * t }
            let q = [mix(p[0], p[1], a), mix(p[1], p[2], a), mix(p[2], p[3], a)]
            return mix(mix(q[0], q[1], b), mix(q[1], q[2], b), c)
        }

        static func value(_ p: [Point], _ t: Float) -> Point { blossom(p, t, t, t) }

        /// The parameter at a fraction of the segment's length, linear within each chord.
        func parameter(atFraction fraction: Float) -> Float {
            guard chords.count > 1 else { return fraction }
            var rest = fraction * length
            for (index, chord) in chords.enumerated() {
                if rest <= chord && chord > 0 { return (Float(index) + rest / chord) / Float(chords.count) }
                rest -= chord
            }
            return 1
        }

        /// The point where the part from `a` to `b` starts, and its element.
        func part(from a: Float, to b: Float) -> (Point, Path.Element) {
            func point(_ p: Point) -> CGPoint { CGPoint(x: CGFloat(p.x), y: CGFloat(p.y)) }
            if points.count == 2 {
                func along(_ t: Float) -> Point { points[0] * (1 - t) + points[1] * t }
                return (along(a), a == 0 && b == 1 ? element ?? .line(to: point(points[1])) : .line(to: point(along(b))))
            }
            // A quadratic comes out as a cubic even where it is whole (trim_curve_pieces).
            if a == 0 && b == 1 && points.count == 4, let element { return (points[0], element) }
            let p = Segment.cubic(points)
            return (Segment.blossom(p, a, a, a),
                    .curve(to: point(Segment.blossom(p, b, b, b)), control1: point(Segment.blossom(p, a, a, b)),
                           control2: point(Segment.blossom(p, a, b, b))))
        }
    }

    private var subpaths: [(segments: [Segment], closed: Bool)] = []

    init(_ elements: [Path.Element]) {
        func point(_ p: CGPoint) -> Point { Point(Float(p.x), Float(p.y)) }
        var start = Point.zero, current = Point.zero
        var segments: [Segment] = []
        func add(_ controls: [Point], _ element: Path.Element) {
            segments.append(Segment([current] + controls, element))
            current = controls[controls.count - 1]
        }
        for element in elements {
            switch element {
            case .move(let p):
                if !segments.isEmpty { subpaths.append((segments, false)) }
                segments = []
                start = point(p)
                current = start
            case .line(let p): add([point(p)], element)
            case .quadCurve(let p, let c): add([point(c), point(p)], element)
            case .curve(let p, let a, let b): add([point(a), point(b), point(p)], element)
            case .closeSubpath:
                segments.append(Segment([current, start], nil))
                subpaths.append((segments, true))
                segments = []
                current = start
            }
        }
        if !segments.isEmpty { subpaths.append((segments, false)) }
    }

    func piece(from: Float, to: Float) -> [Path.Element] {
        let total = subpaths.reduce(Float(0)) { $1.segments.reduce($0) { $0 + $1.length } }
        let low = from * total, high = to * total
        var result: [Path.Element] = []
        var position: Float = 0
        for subpath in subpaths {
            let begins = position
            let ends = subpath.segments.reduce(begins) { $0 + $1.length }
            // A closed subpath that is kept whole gets a close after its closing line (trim_closed_whole).
            let whole = subpath.closed && low <= begins && high >= ends
            var penDown = false
            for segment in subpath.segments {
                let start = position, end = position + segment.length
                position = end
                // From the beginning, a leading segment of no length is kept too (shape_trim_path).
                guard end > low || from <= 0, start < high else {
                    penDown = false
                    continue
                }
                // Where a fraction falls in a segment is taken between the segment's own fractions
                // (trim_closed_whole).
                let first = start / total, last = end / total
                func parameter(_ fraction: Float) -> Float {
                    segment.parameter(atFraction: (fraction - first) / (last - first))
                }
                let a = low <= start ? 0 : parameter(from)
                let b = high >= end ? 1 : parameter(to)
                let (point, element) = segment.part(from: a, to: b)
                if !penDown { result.append(.move(to: CGPoint(x: CGFloat(point.x), y: CGFloat(point.y)))) }
                result.append(element)
                penDown = b == 1
            }
            if whole && penDown { result.append(.closeSubpath) }
        }
        return result
    }
}

/// A shape that draws part of another's path, so that its outline is no convex contour.
internal nonisolated protocol PartialShape {}

private nonisolated struct TrimmedShape<Base: Shape>: SizedShape, PartialShape {
    let shape: Base
    let startFraction: CGFloat
    let endFraction: CGFloat
    var viewSizing: (@MainActor (CGSize) -> CGSize)? { (shape as? any SizedShape)?.viewSizing }
    func path(in rect: CGRect) -> Path { shape.path(in: rect).trimmedPath(from: startFraction, to: endFraction) }
}

public extension Shape {
    nonisolated func trim(from startFraction: CGFloat = 0, to endFraction: CGFloat = 1) -> some Shape {
        TrimmedShape(shape: self, startFraction: startFraction, endFraction: endFraction)
    }
}
