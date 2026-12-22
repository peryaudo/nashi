// SPDX-License-Identifier: Apache-2.0

internal import NashiRuntime
import Glibc

// The paths CGPath derives from a path: docs/spec/CoreGraphics/PathDerived.md.
extension CGPath {
    public func copy(using transform: UnsafePointer<CGAffineTransform>?) -> CGPath? {
        let t = transform?.pointee
        if let t, [t.a, t.b, t.c, t.d, t.tx, t.ty].contains(where: \.isNaN) { return nil }
        let result = CGPath()
        self.transfer(to: result, transform: t)
        return result
    }

    public func copy(strokingWithWidth lineWidth: CGFloat, lineCap: CGLineCap, lineJoin: CGLineJoin,
                     miterLimit: CGFloat, transform: CGAffineTransform = .identity) -> CGPath {
        guard [CGLineCap.butt, .round, .square].contains(lineCap),
              [CGLineJoin.miter, .round, .bevel].contains(lineJoin) else {
            nashiUnimplemented("CGPath.copy(strokingWithWidth:lineCap:lineJoin:miterLimit:transform:)")
        }
        return Self.stroked(core.strokedPath(width: lineWidth, cap: lineCap, join: lineJoin,
                                         miterLimit: miterLimit).applying(transform))
    }

    public func copy(dashingWithPhase phase: CGFloat, lengths: [CGFloat],
                     transform: CGAffineTransform = .identity) -> CGPath {
        Self.stroked(core.dashedCurves(lengths: lengths, phase: phase).applying(transform))
    }

    private static func stroked(_ core: PathCore) -> CGPath {
        let result = CGPath()
        result.core = core
        result.isStroked = true
        return result
    }

    public func flattened(threshold: CGFloat) -> CGPath {
        let result = CGPath()
        result.core = core.flattenedElements(threshold: threshold)
        // A rectangle stays one, though not the builder's (U60).
        result.rectangleDescriptor = rectangleDescriptor
        return result
    }

    public func componentsSeparated(using rule: CGPathFillRule = .winding) -> [CGPath] {
        guard let components = core.separatedComponents(rule: rule) else {
            nashiUnimplemented("CGPath.componentsSeparated(using:)")
        }
        return components.map { component in
            let result = CGPath()
            result.core = component
            return result
        }
    }

    public func normalized(using rule: CGPathFillRule = .winding) -> CGPath {
        nashiUnimplemented("CGPath.normalized(using:)")
    }

    public func union(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        nashiUnimplemented("CGPath.union(_:using:)")
    }

    public func intersection(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        nashiUnimplemented("CGPath.intersection(_:using:)")
    }

    public func subtracting(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        nashiUnimplemented("CGPath.subtracting(_:using:)")
    }

    public func symmetricDifference(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        nashiUnimplemented("CGPath.symmetricDifference(_:using:)")
    }

    public func lineIntersection(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        nashiUnimplemented("CGPath.lineIntersection(_:using:)")
    }

    public func lineSubtracting(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        nashiUnimplemented("CGPath.lineSubtracting(_:using:)")
    }

    public func intersects(_ other: CGPath, using rule: CGPathFillRule = .winding) -> Bool {
        nashiUnimplemented("CGPath.intersects(_:using:)")
    }
}

extension PathCore {
    // Each curve becomes a power of two of chords at equal parameter steps,
    // enough for the bound its second differences give (U58–U60).
    func flattenedElements(threshold: CGFloat) -> PathCore {
        let tolerance = abs(threshold)
        let limit = 1 << 17
        var result = PathCore()
        var current = CGPoint.zero, start = CGPoint.zero
        func chords(_ p: [CGPoint]) {
            let degree = p.count - 1
            var bend: CGFloat = 0
            for i in 0...(degree - 2) {
                let x = p[i].x - 2 * p[i + 1].x + p[i + 2].x
                let y = p[i].y - 2 * p[i + 1].y + p[i + 2].y
                bend = max(bend, CGFloat(hypot(Double(x), Double(y))))
            }
            let needed = CGFloat(degree * (degree - 1)) / 8 * bend
            var count = 1
            if tolerance.isFinite && needed.isFinite {
                while count < limit && CGFloat(count) * CGFloat(count) * tolerance < needed { count *= 2 }
            }
            for i in 1..<max(1, count) {
                let t = CGFloat(i) / CGFloat(count), s = 1 - t
                let weights = degree == 2 ? [s * s, 2 * s * t, t * t]
                    : [s * s * s, 3 * s * s * t, 3 * s * t * t, t * t * t]
                var point = CGPoint.zero
                for (weight, control) in zip(weights, p) {
                    point.x += weight * control.x
                    point.y += weight * control.y
                }
                result.elements.append(.line(point))
            }
            result.elements.append(.line(p[degree]))
            current = p[degree]
        }
        for element in elements {
            switch element {
            case .move(let p):
                start = p
                current = p
                result.elements.append(element)
            case .line(let p):
                current = p
                result.elements.append(element)
            case .close:
                current = start
                result.elements.append(element)
            case .quad(let c, let p): chords([current, c, p])
            case .cubic(let a, let b, let p): chords([current, a, b, p])
            }
        }
        return result
    }

    private struct Contour {
        var curves: [Bezier]
        var polygon: [CGPoint]
        var area: CGFloat {
            zip(polygon.dropFirst(), polygon.dropFirst(2)).reduce(0) {
                $0 + ($1.0 - polygon[0]).cross($1.1 - polygon[0])
            } / 2
        }
        var bounds: CGRect { PathCore.pointBounds(polygon) }

        // Winding containment of a point that is not on this contour.
        func contains(_ point: CGPoint) -> Bool {
            var path = PathCore(elements: [.move(curves[0].points[0])])
            for curve in curves {
                let p = curve.points
                path.elements.append(p.count == 2 ? .line(p[1]) : p.count == 3
                    ? .quad(control: p[1], end: p[2]) : .cubic(control1: p[1], control2: p[2], end: p[3]))
            }
            return path.contains(point, rule: .winding)
        }
    }

    // The filled regions of contours that do not cross or share an edge, each
    // outline with its holes. Others need the paths normalized: nil.
    func separatedComponents(rule: CGPathFillRule) -> [PathCore]? {
        // Areas are products of coordinate differences, which must neither
        // overflow nor vanish. Non-finite coordinates fail the bound too.
        guard elements.allSatisfy({ $0.pointList.allSatisfy { abs($0.x) <= 1e100 && abs($0.y) <= 1e100 } })
        else { return nil }
        var contours: [Contour] = []
        for subpath in subpaths {
            var curves = subpath.curves
            if subpath.end != subpath.start { curves.append(Bezier(points: [subpath.end, subpath.start])) }
            curves.removeAll { curve in curve.points.allSatisfy { $0 == curve.points[0] } }
            guard !curves.isEmpty else { continue }
            let extent = PathCore.pointBounds(curves.flatMap(\.points))
            guard [extent.width, extent.height].allSatisfy({ $0 == 0 || $0 >= 1e-100 }) else { return nil }
            let tolerance = max(extent.width, extent.height) / 1024
            var polygon = [curves[0].points[0]]
            for curve in curves { curve.flatten(tolerance: tolerance, near: nil, into: &polygon) }
            polygon = polygon.indices.filter { polygon[$0] != polygon[($0 + 1) % polygon.count] }
                .map { polygon[$0] }
            guard !polygon.isEmpty else { continue }
            contours.append(Contour(curves: curves, polygon: polygon))
        }
        // Vertices on one line enclose nothing.
        let solid = contours.filter { contour in
            let a = contour.polygon[0]
            guard let b = contour.polygon.first(where: { $0 != a }) else { return false }
            return contour.polygon.contains { (b - a).cross($0 - a) != 0 }
        }
        guard !Self.meet(solid) else { return nil }

        struct Boundary {
            var contour: Contour
            var depth: Int
            var isHole: Bool
        }
        func filled(_ winding: Int) -> Bool { rule == .evenOdd ? winding % 2 != 0 : winding != 0 }
        var boundaries: [Boundary] = []
        for (index, contour) in solid.enumerated() {
            let a = contour.polygon[0], b = contour.polygon[1]
            let sample = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
            var outside = 0, depth = 0
            for (other, container) in solid.enumerated() where other != index && container.contains(sample) {
                outside += container.area > 0 ? 1 : -1
                depth += 1
            }
            let inside = outside + (contour.area > 0 ? 1 : -1)
            if filled(inside) != filled(outside) {
                boundaries.append(Boundary(contour: contour, depth: depth, isHole: !filled(inside)))
            }
        }
        // Deeper outlines come first, then the higher, then the one further left.
        let outlines = boundaries.filter { !$0.isHole }.sorted {
            let a = $0.contour.bounds, b = $1.contour.bounds
            return ($1.depth, b.maxY, a.minX) < ($0.depth, a.maxY, b.minX)
        }
        var holes: [[Contour]] = outlines.map { _ in [] }
        for hole in boundaries where hole.isHole {
            let a = hole.contour.polygon[0], b = hole.contour.polygon[1]
            let sample = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
            let owner = outlines.indices.filter {
                outlines[$0].depth < hole.depth && outlines[$0].contour.contains(sample)
            }.max { outlines[$0].depth < outlines[$1].depth }
            guard let owner else { return nil }
            holes[owner].append(hole.contour)
        }
        return zip(outlines, holes).map { outline, holes in
            var result = PathCore()
            result.addNormalized(outline.contour, isHole: false)
            for hole in holes { result.addNormalized(hole, isHole: true) }
            return result
        }
    }

    // Whether any contour passes a vertex twice, two cross at one, or any two
    // edges cross, overlap or touch other than at two vertices.
    private static func meet(_ contours: [Contour]) -> Bool {
        var passes: [CGPoint: [(contour: Int, before: CGPoint, after: CGPoint)]] = [:]
        for (number, contour) in contours.enumerated() {
            let points = contour.polygon
            for i in points.indices {
                passes[points[i], default: []].append(
                    (number, points[(i + points.count - 1) % points.count], points[(i + 1) % points.count]))
            }
        }
        for (p, shared) in passes {
            func angle(_ q: CGPoint) -> Double { atan2(Double(q.y - p.y), Double(q.x - p.x)) }
            for (i, first) in shared.enumerated() {
                let start = angle(first.before)
                func turn(_ q: CGPoint) -> Double {
                    let difference = angle(q) - start
                    return difference < 0 ? difference + 2 * .pi : difference
                }
                let end = turn(first.after)
                for second in shared.dropFirst(i + 1) {
                    // Two passes cross when one's ends lie on both sides of the other.
                    if second.contour == first.contour ||
                        (turn(second.before) < end) != (turn(second.after) < end) { return true }
                }
            }
        }
        let edges = contours.enumerated().flatMap { number, contour in
            contour.polygon.indices.map { i in
                (number, i, contour.polygon[i], contour.polygon[(i + 1) % contour.polygon.count])
            }
        }
        func side(_ a: CGPoint, _ b: CGPoint, _ p: CGPoint) -> CGFloat { (b - a).cross(p - a) }
        func interior(_ a: CGPoint, _ b: CGPoint, _ p: CGPoint) -> Bool {
            side(a, b, p) == 0 && p != a && p != b &&
                p.x >= min(a.x, b.x) && p.x <= max(a.x, b.x) && p.y >= min(a.y, b.y) && p.y <= max(a.y, b.y)
        }
        for (i, first) in edges.enumerated() {
            for second in edges.dropFirst(i + 1) {
                let (_, _, a, b) = first, (_, _, c, d) = second
                if max(a.x, b.x) < min(c.x, d.x) || max(c.x, d.x) < min(a.x, b.x) ||
                    max(a.y, b.y) < min(c.y, d.y) || max(c.y, d.y) < min(a.y, b.y) { continue }
                if interior(a, b, c) || interior(a, b, d) || interior(c, d, a) || interior(c, d, b) { return true }
                if (a == c && b == d) || (a == d && b == c) { return true }
                // Signs are compared, since a product of two sides can vanish.
                func apart(_ s: CGFloat, _ t: CGFloat) -> Bool { s < 0 && t > 0 || s > 0 && t < 0 }
                if apart(side(a, b, c), side(a, b, d)) && apart(side(c, d, a), side(c, d, b)) { return true }
            }
        }
        return false
    }

    // An outline runs with positive area from its rightmost, then highest
    // vertex; a hole runs the other way from its leftmost, then lowest.
    private mutating func addNormalized(_ contour: Contour, isHole: Bool) {
        var curves = contour.curves
        if (contour.area > 0) == isHole {
            curves = curves.reversed().map { Bezier(points: $0.points.reversed()) }
        }
        // Lines that go straight on are one line.
        var i = 0
        while curves.count > 2 && i < curves.count {
            let a = curves[i], j = (i + 1) % curves.count, b = curves[j]
            let u = a.points.last! - a.points[0], v = b.points.last! - b.points[0]
            if a.points.count == 2 && b.points.count == 2 && u.cross(v) == 0 && u.x * v.x + u.y * v.y > 0 {
                curves[i] = Bezier(points: [a.points[0], b.points[1]])
                curves.remove(at: j)
                if j < i { i -= 1 }
            } else {
                i += 1
            }
        }
        let order = curves.indices.sorted {
            let a = curves[$0].points[0], b = curves[$1].points[0]
            return (a.x, a.y) < (b.x, b.y)
        }
        let first = isHole ? order.first! : order.last!
        let rotated = curves[first...] + curves[..<first]
        elements.append(.move(curves[first].points[0]))
        for (index, curve) in rotated.enumerated() {
            let p = curve.points
            if p.count == 2 {
                if index + 1 < rotated.count { elements.append(.line(p[1])) }
            } else if p.count == 3 {
                elements.append(.quad(control: p[1], end: p[2]))
            } else {
                elements.append(.cubic(control1: p[1], control2: p[2], end: p[3]))
            }
        }
        elements.append(.close)
    }
}
