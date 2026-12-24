// SPDX-License-Identifier: Apache-2.0

internal import NashiRuntime
import Glibc

// The paths CGPath derives by stroking and dashing keep curves and follow the
// element order of docs/spec/CoreGraphics/PathDerived.md, unlike the coverage
// outlines above.
extension PathCore {
    // One side of a segment is offset to its left. The other side is the left
    // side of the reversed segment.
    private struct Segment {
        var curve: Bezier
        var isLine: Bool { curve.points.count == 2 }
        var reversed: Segment { Segment(curve: Bezier(points: curve.points.reversed())) }
        var start: CGPoint { curve.points[0] }
        var end: CGPoint { curve.points.last! }
        var startTangent: CGPoint { (curve.points.first { $0 != start }! - start).unit }
        var endTangent: CGPoint { (end - curve.points.last { $0 != end }!).unit }
        var length: CGFloat { (end - start).magnitude }
    }

    // The segments of a subpath, the closing one included, without those
    // that are a single point.
    private static func segments(_ subpath: Subpath) -> [Segment] {
        var curves = subpath.curves
        if subpath.closed { curves.append(Bezier(points: [subpath.end, subpath.start])) }
        return curves.filter { curve in curve.points.contains { $0 != curve.points[0] } }
            .map { Segment(curve: $0) }
    }

    func strokedPath(width: CGFloat, cap: CGLineCap, join: CGLineJoin, miterLimit: CGFloat) -> PathCore {
        let radius = width.isFinite ? abs(width) / 2 : .nan
        var result = PathCore()
        for subpath in finiteContours.subpaths {
            let segments = Self.segments(subpath)
            if segments.isEmpty {
                // A move alone has no outline; a segment or a close of no length has its caps.
                if subpath.closed || !subpath.curves.isEmpty {
                    result.addDot(at: subpath.start, radius: radius, cap: cap)
                }
                continue
            }
            let back = segments.reversed().map(\.reversed)
            if subpath.closed {
                result.elements.append(.move(segments[0].start + segments[0].startTangent.left * radius))
                result.addSide(segments, radius: radius, join: join, miterLimit: miterLimit, reversalIsOuter: false)
                result.addJoin(segments.last!, segments[0], radius: radius, join: join,
                               miterLimit: miterLimit, reversalIsOuter: false)
                result.elements += [.close, .move(back.last!.end + back.last!.endTangent.left * radius)]
                result.addJoin(back.last!, back[0], radius: radius, join: join,
                               miterLimit: miterLimit, reversalIsOuter: true)
                result.addSide(back, radius: radius, join: join, miterLimit: miterLimit, reversalIsOuter: true)
            } else {
                result.elements.append(.move(segments[0].start + segments[0].startTangent.left * radius))
                result.addSide(segments, radius: radius, join: join, miterLimit: miterLimit, reversalIsOuter: false)
                result.addCap(segments.last!.end, direction: segments.last!.endTangent, radius: radius, cap: cap)
                result.addSide(back, radius: radius, join: join, miterLimit: miterLimit, reversalIsOuter: true)
                result.addCap(back.last!.end, direction: back.last!.endTangent, radius: radius, cap: cap)
            }
            result.elements.append(.close)
        }
        return result
    }

    private mutating func addSide(_ segments: [Segment], radius: CGFloat, join: CGLineJoin,
                                  miterLimit: CGFloat, reversalIsOuter: Bool) {
        for (index, segment) in segments.enumerated() {
            if index > 0 {
                addJoin(segments[index - 1], segment, radius: radius, join: join,
                        miterLimit: miterLimit, reversalIsOuter: reversalIsOuter)
            }
            if segment.isLine {
                elements.append(.line(segment.end + segment.endTangent.left * radius))
            } else {
                for piece in segment.curve.offsetPieces {
                    addOffset(piece, radius: radius, depth: 0)
                }
            }
        }
    }

    // Offsets one cubic: the ends move along their normals and the handles are
    // scaled so that the middle does too. Where that strays by more than a
    // sixteenth of the width, the halves are offset separately.
    private mutating func addOffset(_ curve: Bezier, radius: CGFloat, depth: Int) {
        let p = curve.points
        guard p.contains(where: { $0 != p[0] }) else { return }
        if radius.isNaN {
            let nowhere = CGPoint(x: radius, y: radius)
            elements.append(.cubic(control1: nowhere, control2: nowhere, end: nowhere))
            return
        }
        let source = Segment(curve: curve)
        func offset(_ t: CGFloat) -> CGPoint? {
            let derivative = curve.derivative(at: t)
            guard derivative.magnitude > 0 else { return nil }
            return curve.value(at: t) + derivative.unit.left * radius
        }
        let a = p[0] + source.startTangent.left * radius
        let z = p[3] + source.endTangent.left * radius
        var fitted: Bezier?
        if let middle = offset(0.5) {
            let u = p[1] - p[0], v = p[3] - p[2]
            let r = (middle * 8 - a * 4 - z * 4) * (1 / 3)
            let determinant = v.cross(u)
            var k: (CGFloat, CGFloat) = (1, 1)
            if abs(determinant) > 1e-9 * u.magnitude * v.magnitude {
                k = (v.cross(r) / determinant, u.cross(r) / determinant)
            } else {
                let w = u - v
                let square = w.x * w.x + w.y * w.y
                if square > 0 {
                    let scale = (r.x * w.x + r.y * w.y) / square
                    k = (scale, scale)
                }
            }
            let c1 = a + u * k.0, c2 = z - v * k.1
            if [c1, c2].allSatisfy({ $0.x.isFinite && $0.y.isFinite }) {
                fitted = Bezier(points: [a, c1, c2, z])
            }
        }
        let fits = fitted.map { fitted in
            [CGFloat(0.25), 0.75].allSatisfy { t in
                offset(t).map { fitted.distance(to: $0, near: t) <= radius / 8 } ?? false
            }
        } ?? false
        if let fitted, fits || depth == 8 {
            elements.append(.cubic(control1: fitted.points[1], control2: fitted.points[2], end: z))
        } else if depth < 8 {
            let halves = curve.split(at: 0.5)
            addOffset(halves.0, radius: radius, depth: depth + 1)
            addOffset(halves.1, radius: radius, depth: depth + 1)
        } else {
            elements.append(.line(z))
        }
    }

    private mutating func addJoin(_ incoming: Segment, _ outgoing: Segment, radius: CGFloat,
                                  join: CGLineJoin, miterLimit: CGFloat, reversalIsOuter: Bool) {
        let p = outgoing.start
        let d1 = incoming.endTangent, d2 = outgoing.startTangent
        let n1 = d1.left, n2 = d2.left
        let target = p + n2 * radius
        // Tangent-continuous segments meet without an element.
        let gap = (n2 - n1).magnitude * radius
        if gap <= 1e-9 * max(1, radius) { return }
        var turn = d1.cross(d2)
        let dot = d1.x * d2.x + d1.y * d2.y
        if abs(turn) < 1e-12 { turn = 0 }
        if turn > 0 || (turn == 0 && dot < 0 && !reversalIsOuter) {
            // Segments too short for their inner sides to meet go through the vertex.
            if turn > 0 {
                let reach = radius * turn / (1 + dot)
                if incoming.length < reach || outgoing.length < reach { elements.append(.line(p)) }
            }
        } else if join == .round {
            let angle = CGFloat(atan2(Double(abs(turn)), Double(dot)))
            let handle = radius * CGFloat(4.0 / 3.0 * tan(Double(angle / 4)))
            elements.append(.cubic(control1: p + n1 * radius + d1 * handle,
                                   control2: target - d2 * handle, end: target))
            return
        } else if join == .miter {
            let bisector = n1 + n2
            let length = bisector.magnitude
            if length > 0 && 2 / length <= miterLimit {
                elements.append(.line(p + bisector * (2 * radius / (length * length))))
            }
        }
        elements.append(.line(target))
    }

    private mutating func addCap(_ p: CGPoint, direction: CGPoint, radius: CGFloat, cap: CGLineCap) {
        let along = direction * radius, side = direction.left * radius
        if cap == .round {
            let k: CGFloat = 0.5522847498
            elements.append(.cubic(control1: p + side + along * k, control2: p + along + side * k, end: p + along))
            elements.append(.cubic(control1: p + along - side * k, control2: p - side + along * k, end: p - side))
            return
        }
        if cap == .square {
            elements += [.line(p + side + along), .line(p - side + along)]
        }
        elements.append(.line(p - side))
    }

    private mutating func addDot(at p: CGPoint, radius: CGFloat, cap: CGLineCap) {
        let diagonal = CGFloat(0.5.squareRoot())
        let direction = CGPoint(x: diagonal, y: diagonal)
        if cap == .round {
            elements.append(.move(p + direction.left * radius))
            addCap(p, direction: direction, radius: radius, cap: cap)
            addCap(p, direction: direction * -1, radius: radius, cap: cap)
            elements.append(.close)
        } else if cap == .square {
            let r = radius * CGFloat(2.0.squareRoot())
            elements += [.move(p - CGPoint(x: r, y: 0)), .line(p + CGPoint(x: 0, y: r)),
                         .line(p + CGPoint(x: r, y: 0)), .line(p - CGPoint(x: 0, y: r)), .close]
        }
    }

    // Cuts each subpath into open pieces of the pattern, curves staying curves.
    func dashedCurves(lengths: [CGFloat], phase: CGFloat, byShapeChords: Bool = false) -> PathCore {
        guard !lengths.isEmpty, !phase.isNaN, !lengths.contains(where: \.isNaN) else { return self }
        let magnitudes = lengths.map { abs($0) }
        let pattern = magnitudes.count.isMultiple(of: 2) ? magnitudes : magnitudes + magnitudes
        let period = pattern.reduce(0, +)
        guard period > 0 else { return PathCore() }
        // No result is known for an infinite phase, and a negative one has no
        // place in a pattern of infinite length.
        guard phase.isFinite, period.isFinite || phase >= 0 else {
            nashiUnimplemented("CGPath.copy(dashingWithPhase:lengths:transform:)")
        }
        var offset = period.isFinite ? phase.truncatingRemainder(dividingBy: period) : phase
        if offset < 0 { offset += period }
        var initial = 0
        while offset > 0 && offset >= pattern[initial] {
            offset -= pattern[initial]
            initial = (initial + 1) % pattern.count
        }
        var result = PathCore()
        for subpath in finiteContours.subpaths {
            let segments = Self.segments(subpath)
            var index = initial
            // Every dash of no length is given 2^-16, and the gap after it
            // is shorter by as much (U22).
            var borrowed: CGFloat = 0
            func length(of index: Int) -> CGFloat {
                if !index.isMultiple(of: 2) {
                    defer { borrowed = 0 }
                    return max(0, pattern[index] - borrowed)
                }
                if pattern[index] > 0 { return pattern[index] }
                borrowed = 1 / 65536
                return borrowed
            }
            var remaining = offset > 0 ? pattern[index] - offset : length(of: index)
            var painting = false
            func advance() {
                while remaining == 0 {
                    painting = false
                    index = (index + 1) % pattern.count
                    remaining = length(of: index)
                }
            }
            for (number, segment) in segments.enumerated() {
                let curve = segment.curve
                let spans = byShapeChords && curve.points.count > 2 ? curve.shapeChords : nil
                let length = spans?.reduce(0, +) ?? curve.length
                // A length that overflows cannot be measured out, and more than
                // a million pieces in one segment are not built.
                guard length.isFinite, length / period < 1_048_576 else {
                    nashiUnimplemented("CGPath.copy(dashingWithPhase:lengths:transform:)")
                }
                var position: CGFloat = 0
                var t: CGFloat = 0
                while position < length {
                    let step = min(remaining, length - position)
                    let next = step == length - position ? length : position + step
                    let u = next == length ? 1 : spans.map { parameter(atLength: next, chords: $0) }
                        ?? curve.parameter(atLength: next, total: length)
                    if index.isMultiple(of: 2) {
                        let piece = curve.part(from: t, to: u)
                        if !painting { result.elements.append(.move(piece.points[0])) }
                        result.elements.append(piece.element)
                        painting = true
                    }
                    position = next
                    t = u
                    remaining -= step
                    // A boundary at the end of the subpath starts nothing.
                    if position < length || number + 1 < segments.count { advance() }
                }
            }
        }
        return result
    }
}

private extension Bezier {
    var element: PathCore.Element {
        switch points.count {
        case 2: return .line(points[1])
        case 3: return .quad(control: points[1], end: points[2])
        default: return .cubic(control1: points[1], control2: points[2], end: points[3])
        }
    }

    // A quadratic is offset as two cubics, cut where it bends most.
    var offsetPieces: [Bezier] {
        guard points.count == 3 else { return [self] }
        let a = points[0] - points[1], b = points[2] - points[1]
        let bend = a + b
        let square = bend.x * bend.x + bend.y * bend.y
        let t = square > 0 ? (a.x * bend.x + a.y * bend.y) / square : 0
        let parts: [Bezier]
        if t > 0 && t < 1 {
            let halves = split(at: t)
            parts = [halves.0, halves.1]
        } else {
            parts = [self]
        }
        return parts.map { part in
            let q = part.points
            return Bezier(points: [q[0], q[0] + (q[1] - q[0]) * (2 / 3),
                                   q[2] + (q[1] - q[2]) * (2 / 3), q[2]])
        }
    }

    func derivative(at t: CGFloat) -> CGPoint {
        let differences = zip(points.dropFirst(), points).map { ($0 - $1) * CGFloat(points.count - 1) }
        return differences.count == 1 ? differences[0] : Bezier(points: differences).value(at: t)
    }

    func distance(to point: CGPoint, near parameter: CGFloat) -> CGFloat {
        var t = parameter
        for _ in 0..<8 {
            let d = derivative(at: t), miss = value(at: t) - point
            let square = d.x * d.x + d.y * d.y
            guard square > 0 else { break }
            t = min(1, max(0, t - (miss.x * d.x + miss.y * d.y) / square))
        }
        return (value(at: t) - point).magnitude
    }

    func part(from start: CGFloat, to end: CGFloat) -> Bezier {
        let head = end < 1 ? split(at: end).0 : self
        return start > 0 ? head.split(at: start / end).1 : head
    }

    var length: CGFloat { length(from: 0, to: 1, depth: 0) }

    // Five-point Gauss-Legendre quadrature of the speed, halving the interval
    // while the halves disagree with it.
    private func length(from a: CGFloat, to b: CGFloat, depth: Int) -> CGFloat {
        if points.count == 2 { return (points[1] - points[0]).magnitude * (b - a) }
        func estimate(_ a: CGFloat, _ b: CGFloat) -> CGFloat {
            let nodes: [(CGFloat, CGFloat)] = [
                (0, 0.5688888888888889),
                (-0.5384693101056831, 0.4786286704993665), (0.5384693101056831, 0.4786286704993665),
                (-0.906179845938664, 0.2369268850561891), (0.906179845938664, 0.2369268850561891)]
            let half = (b - a) / 2, middle = (a + b) / 2
            return nodes.reduce(0) { $0 + $1.1 * derivative(at: middle + half * $1.0).magnitude } * half
        }
        let middle = (a + b) / 2
        let whole = estimate(a, b), halves = estimate(a, middle) + estimate(middle, b)
        if depth == 16 || abs(whole - halves) <= 1e-10 * halves { return halves }
        return length(from: a, to: middle, depth: depth + 1) + length(from: middle, to: b, depth: depth + 1)
    }

    func parameter(atLength target: CGFloat, total: CGFloat) -> CGFloat {
        if points.count == 2 { return target / total }
        var low: CGFloat = 0, high: CGFloat = 1
        for _ in 0..<60 {
            let middle = (low + high) / 2
            if length(from: 0, to: middle, depth: 0) < target { low = middle } else { high = middle }
        }
        return (low + high) / 2
    }
}
