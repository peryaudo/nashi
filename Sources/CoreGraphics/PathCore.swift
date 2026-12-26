// SPDX-License-Identifier: Apache-2.0

import Glibc

// Drawing-independent geometry. Angles and winding are in the path's own
// coordinate system. The public API layer can choose its own element ordering.
struct PathCore {
    enum Element: Hashable {
        case move(CGPoint)
        case line(CGPoint)
        case quad(control: CGPoint, end: CGPoint)
        case cubic(control1: CGPoint, control2: CGPoint, end: CGPoint)
        case close

        var points: [CGPoint] {
            switch self {
            case .move(let p), .line(let p): return [p]
            case .quad(let c, let p): return [c, p]
            case .cubic(let a, let b, let p): return [a, b, p]
            case .close: return []
            }
        }

        func applying(_ transform: CGAffineTransform) -> Element {
            switch self {
            case .move(let p): return .move(p.applying(transform))
            case .line(let p): return .line(p.applying(transform))
            case .quad(let c, let p): return .quad(control: c.applying(transform), end: p.applying(transform))
            case .cubic(let a, let b, let p):
                return .cubic(control1: a.applying(transform), control2: b.applying(transform), end: p.applying(transform))
            case .close: return .close
            }
        }
    }

    enum FillRule { case winding, evenOdd }

    struct Polyline {
        var points: [CGPoint]
        var closed: Bool
        // Indices of points where the outline is a curve without a corner.
        var smooth: Set<Int> = []
    }

    var elements: [Element] = []

    func applying(_ transform: CGAffineTransform) -> PathCore {
        PathCore(elements: elements.map { $0.applying(transform) })
    }

    // Invalid coordinates are retained in path values, but cannot contribute
    // coverage. Keep independent finite contours available for drawing.
    var finiteContours: PathCore {
        var result = PathCore()
        var contour: [Element] = []
        var valid = true
        func finish() {
            if valid { result.elements += contour }
            contour.removeAll(keepingCapacity: true)
            valid = true
        }
        for element in elements {
            if case .move = element { finish() }
            valid = valid && element.points.allSatisfy { $0.x.isFinite && $0.y.isFinite }
            contour.append(element)
        }
        finish()
        return result
    }

    static func rectangle(_ rect: CGRect) -> PathCore {
        PathCore(elements: [
            .move(CGPoint(x: rect.minX, y: rect.minY)),
            .line(CGPoint(x: rect.maxX, y: rect.minY)),
            .line(CGPoint(x: rect.maxX, y: rect.maxY)),
            .line(CGPoint(x: rect.minX, y: rect.maxY)), .close
        ])
    }

    static func ellipse(_ rect: CGRect) -> PathCore {
        var path = PathCore()
        path.addArc(center: CGPoint(x: rect.midX, y: rect.midY),
                    radiusX: rect.width / 2, radiusY: rect.height / 2,
                    start: 0, sweep: 2 * .pi)
        path.elements.append(.close)
        return path
    }

    static func roundedRectangle(_ rect: CGRect, radiusX: CGFloat, radiusY: CGFloat,
                                 allowingNonfiniteRadii: Bool = false, clampingRadii: Bool = true,
                                 omittingNonfiniteCorners: Bool = false) -> PathCore {
        precondition(allowingNonfiniteRadii || (radiusX.isFinite && radiusY.isFinite))
        let rx = clampingRadii && !radiusX.isNaN ? min(max(0, radiusX), rect.width / 2) : radiusX
        let ry = clampingRadii && !radiusY.isNaN ? min(max(0, radiusY), rect.height / 2) : radiusY
        if rx <= 0 || ry <= 0 { return rectangle(rect) }
        var path = PathCore()
        for (center, start) in [
            (CGPoint(x: rect.maxX - rx, y: rect.minY + ry), -CGFloat.pi / 2),
            (CGPoint(x: rect.maxX - rx, y: rect.maxY - ry), CGFloat(0)),
            (CGPoint(x: rect.minX + rx, y: rect.maxY - ry), CGFloat.pi / 2),
            (CGPoint(x: rect.minX + rx, y: rect.minY + ry), CGFloat.pi)
        ] {
            if omittingNonfiniteCorners && (!center.x.isFinite || !center.y.isFinite) { continue }
            path.addArc(center: center, radiusX: rx, radiusY: ry, start: start, sweep: .pi / 2, allowingNonfiniteGeometry: allowingNonfiniteRadii)
        }
        path.elements.append(.close)
        return path
    }

    // A signed sweep of at most one revolution, split into cubic Béziers of
    // at most a quarter turn. The tangent factor is 4/3 tan(sweep/4).
    mutating func addArc(center: CGPoint, radiusX: CGFloat, radiusY: CGFloat,
                         start: CGFloat, sweep: CGFloat, allowingNonfiniteGeometry: Bool = false) {
        precondition(allowingNonfiniteGeometry || (center.x.isFinite && center.y.isFinite && radiusX.isFinite && radiusY.isFinite))
        precondition(start.isFinite && sweep.isFinite && abs(sweep) <= 2 * .pi)
        precondition(!(radiusX < 0) && !(radiusY < 0))
        func direction(_ angle: CGFloat) -> CGPoint {
            let a = angle.truncatingRemainder(dividingBy: 2 * .pi)
            switch a {
            case 0: return CGPoint(x: 1, y: 0)
            case .pi / 2, -3 * .pi / 2: return CGPoint(x: 0, y: 1)
            case .pi, -.pi: return CGPoint(x: -1, y: 0)
            case -.pi / 2, 3 * .pi / 2: return CGPoint(x: 0, y: -1)
            default: return CGPoint(x: CGFloat(cos(Double(a))), y: CGFloat(sin(Double(a))))
            }
        }
        func point(_ angle: CGFloat) -> CGPoint {
            let unit = direction(angle)
            return CGPoint(x: center.x + radiusX * unit.x, y: center.y + radiusY * unit.y)
        }
        func tangent(_ angle: CGFloat) -> CGPoint {
            let unit = direction(angle)
            return CGPoint(x: -radiusX * unit.y, y: radiusY * unit.x)
        }
        let angle = start.truncatingRemainder(dividingBy: 2 * .pi)
        let initial = point(angle)
        if elements.isEmpty { elements.append(.move(initial)) }
        else { elements.append(.line(initial)) }
        guard sweep != 0 else { return }
        let count = max(1, Int((abs(sweep) / (.pi / 2)).rounded(.up)))
        let step = sweep / CGFloat(count)
        let factor = CGFloat(4.0 / 3.0 * tan(Double(step / 4)))
        for i in 0..<count {
            let a = angle + CGFloat(i) * step, b = angle + CGFloat(i + 1) * step
            let p = point(a), u = tangent(a)
            let fullTurnEnd = i + 1 == count && abs(sweep) == 2 * .pi
            let q = fullTurnEnd ? initial : point(b)
            let v = tangent(fullTurnEnd ? angle : b)
            elements.append(.cubic(control1: CGPoint(x: p.x + factor * u.x, y: p.y + factor * u.y),
                                   control2: CGPoint(x: q.x - factor * v.x, y: q.y - factor * v.y), end: q))
        }
    }

    struct Subpath {
        var start: CGPoint
        var curves: [Bezier] = []
        var closed = false
        var end: CGPoint { curves.last?.points.last ?? start }
    }

    var subpaths: [Subpath] { subpaths(retracing: false) }

    // A segment right after a close starts a new subpath at the closed one's
    // start; the set operations first go on to its last point before the close.
    func subpaths(retracing: Bool) -> [Subpath] {
        var result: [Subpath] = []
        var current: Subpath?
        func resumed(_ subpath: Subpath) -> Subpath {
            var next = Subpath(start: subpath.start)
            if retracing && subpath.end != subpath.start {
                next.curves.append(Bezier(points: [subpath.start, subpath.end]))
            }
            return next
        }
        for element in elements {
            switch element {
            case .move(let p):
                precondition(p.x.isFinite && p.y.isFinite)
                if let current { result.append(current) }
                current = Subpath(start: p)
            case .close:
                if var subpath = current {
                    subpath.closed = true
                    current = subpath
                }
            case .line(let p):
                if let subpath = current, subpath.closed {
                    result.append(subpath)
                    current = resumed(subpath)
                }
                if let start = current?.end { current?.curves.append(Bezier(points: [start, p])) }
            case .quad(let c, let p):
                if let subpath = current, subpath.closed {
                    result.append(subpath)
                    current = resumed(subpath)
                }
                if let start = current?.end { current?.curves.append(Bezier(points: [start, c, p])) }
            case .cubic(let a, let b, let p):
                if let subpath = current, subpath.closed {
                    result.append(subpath)
                    current = resumed(subpath)
                }
                if let start = current?.end { current?.curves.append(Bezier(points: [start, a, b, p])) }
            }
        }
        if let current { result.append(current) }
        return result
    }

    var controlBounds: CGRect { bounds(tight: false) }
    var curveBounds: CGRect { bounds(tight: true) }

    private func bounds(tight: Bool) -> CGRect {
        var result = CGRect.null
        for subpath in subpaths {
            result = result.union(CGRect(origin: subpath.start, size: .zero))
            for curve in subpath.curves {
                let points = tight ? curve.extremePoints : curve.points
                for point in points { result = result.union(CGRect(origin: point, size: .zero)) }
            }
        }
        return result
    }

    func flattened(tolerance: CGFloat, near region: CGRect? = nil) -> [Polyline] {
        precondition(tolerance.isFinite && tolerance > 0)
        return subpaths.map { subpath in
            var points = [subpath.start]
            var smooth: Set<Int> = []
            var previous: Bezier?
            for curve in subpath.curves {
                if previous?.continuesSmoothly(into: curve) == true { smooth.insert(points.count - 1) }
                let first = points.count
                curve.flatten(tolerance: tolerance, near: region, into: &points)
                if curve.points.count > 2 { smooth.formUnion(first..<(points.count - 1)) }
                previous = curve
            }
            if subpath.closed, subpath.end == subpath.start, let first = subpath.curves.first,
               previous?.continuesSmoothly(into: first) == true {
                smooth.insert(0)
            }
            return Polyline(points: points, closed: subpath.closed, smooth: smooth)
        }
    }

    // Filling implicitly closes every open subpath. CGPath's containment
    // query closes only the last one, and counts a segment's upper end in y
    // instead of its lower one, which shows where a subpath stays open.
    func contains(_ point: CGPoint, rule: FillRule, includingBoundary: Bool = false,
                  includingOpenLines: Bool = true, asPathQuery: Bool = false) -> Bool {
        guard point.x.isFinite && point.y.isFinite else { return false }
        var winding = 0
        let subpaths = subpaths
        for (index, subpath) in subpaths.enumerated() {
            let onLines = includingBoundary && (includingOpenLines || subpath.closed)
            for curve in subpath.curves {
                if onLines && curve.onBoundary(point) { return true }
                winding += curve.crossings(at: point, countingUpperEnd: asPathQuery)
            }
            // A lone move keeps its degenerate edge, and so contains itself.
            if asPathQuery && !subpath.closed && !subpath.curves.isEmpty && index != subpaths.count - 1 {
                continue
            }
            let closing = Bezier(points: [subpath.end, subpath.start])
            if onLines && closing.onBoundary(point) { return true }
            winding += closing.crossings(at: point, countingUpperEnd: asPathQuery)
        }
        return rule == .evenOdd ? winding % 2 != 0 : winding != 0
    }
}

struct Bezier {
    var points: [CGPoint]

    init(points: [CGPoint]) {
        precondition(points.allSatisfy { $0.x.isFinite && $0.y.isFinite })
        self.points = points
    }

    // Two curves whose tangents have the same direction where they meet.
    func continuesSmoothly(into next: Bezier) -> Bool {
        guard points.count > 2, next.points.count > 2,
              let end = points.last, let before = points.last(where: { $0 != end }),
              let after = next.points.first(where: { $0 != next.points[0] }) else { return false }
        let a = CGPoint(x: end.x - before.x, y: end.y - before.y)
        let b = CGPoint(x: after.x - next.points[0].x, y: after.y - next.points[0].y)
        let lengths = CGFloat(hypot(Double(a.x), Double(a.y)) * hypot(Double(b.x), Double(b.y)))
        return abs(a.x * b.y - a.y * b.x) <= lengths / 1_000_000 && a.x * b.x + a.y * b.y > 0
    }

    func split(at t: CGFloat) -> (Bezier, Bezier) {
        var level = points
        var left = [level[0]], right = [level.last!]
        while level.count > 1 {
            level = zip(level, level.dropFirst()).map { a, b in
                CGPoint(x: (1 - t) * a.x + t * b.x, y: (1 - t) * a.y + t * b.y)
            }
            left.append(level[0])
            right.append(level.last!)
        }
        return (Bezier(points: left), Bezier(points: right.reversed()))
    }

    func value(at t: CGFloat) -> CGPoint { split(at: t).0.points.last! }

    // Roots of the derivative, with its coefficients scaled to avoid overflow
    // in the discriminant. Only extrema strictly within the segment matter.
    private func extrema(_ coordinate: (CGPoint) -> CGFloat) -> [CGFloat] {
        let values = points.map(coordinate)
        var d = zip(values.dropFirst(), values).map { $0 - $1 }
        if d.contains(where: { !$0.isFinite }) {
            let scale = values.map { abs($0) }.max()!
            let scaled = values.map { $0 / scale }
            d = zip(scaled.dropFirst(), scaled).map { $0 - $1 }
        }
        let scale = d.map { abs($0) }.max()!
        guard scale > 0 else { return [] }
        d = d.map { $0 / scale }
        var roots: [CGFloat] = []
        if d.count == 2 {
            let b = d[1] - d[0]
            if b != 0 { roots = [-d[0] / b] }
        } else if d.count == 3 {
            let a = d[0] - 2 * d[1] + d[2], b = 2 * (d[1] - d[0]), c = d[0]
            if a == 0 {
                if b != 0 { roots = [-c / b] }
            } else {
                let discriminant = b * b - 4 * a * c
                if discriminant >= 0 {
                    let root = CGFloat(sqrt(Double(discriminant)))
                    let q = -(b + (b < 0 ? -root : root)) / 2
                    roots = q == 0 ? [-b / (2 * a)] : [q / a, c / q]
                }
            }
        }
        return roots.filter { $0 > 0 && $0 < 1 }.sorted()
    }

    var extremePoints: [CGPoint] {
        [points[0], points.last!] + (extrema { $0.x } + extrema { $0.y }).map { value(at: $0) }
    }

    // The distance of every control point to the chord bounds the distance
    // of the entire Bézier to that segment, by convexity.
    func flatten(tolerance: CGFloat, near region: CGRect?, into output: inout [CGPoint]) {
        let a = points[0], b = points.last!
        // A curve whose control hull is outside one side of the region can
        // be replaced by its chord without changing winding inside it.
        if let region, points.allSatisfy({ $0.x < region.minX }) ||
            points.allSatisfy({ $0.x > region.maxX }) ||
            points.allSatisfy({ $0.y < region.minY }) ||
            points.allSatisfy({ $0.y > region.maxY }) {
            output.append(b)
            return
        }
        var offsets = points.map { CGPoint(x: $0.x - a.x, y: $0.y - a.y) }
        var scale: CGFloat = 1
        if offsets.contains(where: { !$0.x.isFinite || !$0.y.isFinite }) {
            scale = points.map { max(abs($0.x), abs($0.y)) }.max()!
            offsets = points.map { CGPoint(x: $0.x / scale - a.x / scale, y: $0.y / scale - a.y / scale) }
        }
        let extent = offsets.map { max(abs($0.x), abs($0.y)) }.max()!
        if extent == 0 { output.append(b); return }
        offsets = offsets.map { CGPoint(x: $0.x / extent, y: $0.y / extent) }
        let dx = offsets.last!.x, dy = offsets.last!.y
        let length = CGFloat(hypot(Double(dx), Double(dy)))
        let flat = offsets.dropFirst().dropLast().allSatisfy { p in
            let x = p.x, y = p.y
            let along = length == 0 ? 0 : min(length, max(0, x * (dx / length) + y * (dy / length)))
            let distance = length == 0 ? hypot(Double(x), Double(y)) :
                hypot(Double(x - along * (dx / length)), Double(y - along * (dy / length)))
            return distance <= Double(tolerance / scale / extent)
        }
        if flat { output.append(b); return }
        let (left, right) = split(at: 0.5)
        for part in [left, right] {
            // Stop if subdivision can no longer change floating-point coordinates.
            if part.points == points { output.append(part.points.last!) }
            else { part.flatten(tolerance: tolerance, near: region, into: &output) }
        }
    }

    func onBoundary(_ point: CGPoint) -> Bool {
        if point == points.first || point == points.last { return true }
        if points.count > 2 {
            // On each monotone interval a coordinate identifies the point on
            // the curve. Evaluate the other coordinate at that parameter.
            let coordinate: (CGPoint) -> CGFloat = points.allSatisfy { $0.x == points[0].x } ?
                { $0.y } : { $0.x }
            let target = coordinate(point)
            let cuts = [CGFloat(0)] + extrema(coordinate) + [CGFloat(1)]
            for (start, end) in zip(cuts, cuts.dropFirst()) {
                let a = value(at: start), b = value(at: end)
                if point == a || point == b { return true }
                guard target >= min(coordinate(a), coordinate(b)),
                      target <= max(coordinate(a), coordinate(b)),
                      coordinate(a) != coordinate(b) else { continue }
                let ascending = coordinate(a) < coordinate(b)
                var low = start, high = end
                while true {
                    let mid = (low + high) / 2
                    if mid == low || mid == high { break }
                    let p = value(at: mid)
                    if point == p { return true }
                    if (coordinate(p) < target) == ascending { low = mid }
                    else { high = mid }
                }
                if point == value(at: low) || point == value(at: high) { return true }
            }
            return false
        }
        let a = points[0], b = points[1]
        return point.x >= min(a.x, b.x) && point.x <= max(a.x, b.x)
            && point.y >= min(a.y, b.y) && point.y <= max(a.y, b.y)
            && (point.x - a.x) * (b.y - a.y) == (point.y - a.y) * (b.x - a.x)
    }

    // Split the parameter interval at horizontal tangencies. On each monotone
    // interval, a half-open ray crossing has a unique parameter value.
    func crossings(at point: CGPoint, countingUpperEnd: Bool) -> Int {
        let cuts = [CGFloat(0)] + extrema { $0.y } + [CGFloat(1)]
        var result = 0
        for (start, end) in zip(cuts, cuts.dropFirst()) {
            let a = value(at: start), b = value(at: end)
            let bottom = min(a.y, b.y), top = max(a.y, b.y)
            guard countingUpperEnd ? point.y > bottom && point.y <= top
                                   : point.y >= bottom && point.y < top else { continue }
            let ascending = a.y < b.y
            var low = start, high = end
            while true {
                let mid = (low + high) / 2
                if mid == low || mid == high { break }
                if (value(at: mid).y < point.y) == ascending { low = mid }
                else { high = mid }
            }
            if value(at: (low + high) / 2).x > point.x { result += ascending ? 1 : -1 }
        }
        return result
    }
}

// Nashi-owned Swift ABI bridge for SwiftUI's element-backed paths. The
// command identifiers are 0 move, 1 line, 2 quadratic, 3 cubic, and 4 close.
// Points are in control-point-first order with the endpoint last.
internal func pathCore(from commands: [(UInt8, [CGPoint])]) -> PathCore {
    PathCore(elements: commands.map { kind, points in
        switch (kind, points.count) {
        case (0, 1): return .move(points[0])
        case (1, 1): return .line(points[0])
        case (2, 2): return .quad(control: points[0], end: points[1])
        case (3, 3): return .cubic(control1: points[0], control2: points[1], end: points[2])
        case (4, 0): return .close
        default: preconditionFailure("Invalid Nashi path command")
        }
    })
}

@_silgen_name("_NashiSwiftUIPathBounds")
@usableFromInline
internal func nashiSwiftUIPathBounds(_ commands: [(UInt8, [CGPoint])]) -> CGRect {
    let bounds = pathCore(from: commands).finiteContours.curveBounds
    guard !bounds.isNull else { return bounds }
    // SwiftUI's bounds are in single precision (SwiftUI/PathBuilding relative_turns, arc_radius).
    let minX = Float(bounds.minX), minY = Float(bounds.minY)
    return CGRect(x: CGFloat(minX), y: CGFloat(minY),
                  width: CGFloat(Float(bounds.maxX) - minX), height: CGFloat(Float(bounds.maxY) - minY))
}

@_silgen_name("_NashiSwiftUIPathContains")
@usableFromInline
internal func nashiSwiftUIPathContains(_ commands: [(UInt8, [CGPoint])], _ point: CGPoint, _ evenOdd: Bool) -> Bool {
    pathCore(from: commands).finiteContours.contains(point, rule: evenOdd ? .evenOdd : .winding)
}

extension PathCore.Element {
    var pointList: [CGPoint] {
        switch self {
        case .move(let p), .line(let p): return [p]
        case .quad(let c, let p): return [c, p]
        case .cubic(let a, let b, let p): return [a, b, p]
        case .close: return []
        }
    }
    var elementType: CGPathElementType {
        switch self {
        case .move: return .moveToPoint
        case .line: return .addLineToPoint
        case .quad: return .addQuadCurveToPoint
        case .cubic: return .addCurveToPoint
        case .close: return .closeSubpath
        }
    }
}

extension PathCore {
    // The value API uses the observed quarter-circle handle constant.
    static func valueArc(center: CGPoint, radiusX: CGFloat, radiusY: CGFloat,
                         start: CGFloat, sweep: CGFloat, transform: CGAffineTransform = .identity) -> PathCore {
        let cosine = CGFloat(cos(Double(start)))
        let sine = CGFloat(sin(Double(start)))
        let linear = CGAffineTransform(a: transform.a, b: transform.b, c: transform.c, d: transform.d, tx: 0, ty: 0)
        let axisX = CGPoint(x: radiusX * cosine, y: radiusY * sine).applying(linear)
        let axisY = CGPoint(x: -radiusX * sine, y: radiusY * cosine).applying(linear)
        let origin = center.applying(transform)
        func point(_ u: CGPoint) -> CGPoint {
            CGPoint(x: origin.x + (u.y * axisY.x).addingProduct(u.x, axisX.x),
                    y: origin.y + (u.y * axisY.y).addingProduct(u.x, axisX.y))
        }
        var u = CGPoint(x: 1, y: 0)
        var path = PathCore(elements: [.move(point(u))])
        guard sweep.isFinite else { return path }
        let quarter = CGFloat.pi / 2
        let sign: CGFloat = sweep < 0 ? -1 : 1
        var remaining = abs(sweep)
        while remaining > 0 {
            let angle = min(quarter, remaining)
            // A remainder whose cosine rounds to unity has no distinguishable
            // radial deviation from the preceding quarter.
            if angle < quarter && cos(Double(angle)) == 1 && path.elements.count > 1 { break }
            let step = angle * sign
            let v: CGPoint
            if angle == quarter {
                v = CGPoint(x: -sign * u.y, y: sign * u.x)
            } else {
                v = CGPoint(x: CGFloat(cos(Double(sweep))), y: CGFloat(sin(Double(sweep))))
            }
            let factor = angle == quarter ? sign * 0.5522847498 :
                CGFloat(4.0 / 3.0 * (sin(Double(step / 4)) / cos(Double(step / 4))))
            let a = CGPoint(x: u.x.addingProduct(-factor, u.y), y: u.y.addingProduct(factor, u.x))
            let b = CGPoint(x: v.x.addingProduct(factor, v.y), y: v.y.addingProduct(-factor, v.x))
            path.elements.append(.cubic(control1: point(a), control2: point(b), end: point(v)))
            u = v
            let next = remaining - angle
            guard next < remaining else { break }
            remaining = next
        }
        return path
    }

    static func valueEllipse(_ rect: CGRect, transform: CGAffineTransform = .identity) -> PathCore {
        let rx = rect.width / 2, ry = rect.height / 2
        let minimum = CGPoint(x: rect.minX, y: rect.minY).applying(transform)
        var frame = transform
        frame.tx = minimum.x + (rx * transform.a + ry * transform.c)
        frame.ty = minimum.y + (rx * transform.b + ry * transform.d)
        var path = valueArc(center: .zero, radiusX: rx, radiusY: ry,
                            start: 0, sweep: 2 * .pi, transform: frame)
        path.elements.append(.close)
        return path
    }

    // Tangent arcs use the contact point as the origin and place each handle
    // relative to its endpoint. This preserves the small rotated components.
    static func tangentArc(from start: CGPoint, corner: CGPoint, to end: CGPoint,
                           radius: CGFloat) -> PathCore {
        let ax = corner.x - start.x, ay = corner.y - start.y
        let bx = end.x - corner.x, by = end.y - corner.y
        let aLength = CGFloat(hypot(Double(ax), Double(ay)))
        let bLength = CGFloat(hypot(Double(bx), Double(by)))
        let cross = ax * by - ay * bx
        guard aLength > 0, bLength > 0, cross != 0,
              aLength.isFinite, bLength.isFinite else {
            return PathCore(elements: [.move(corner)])
        }
        let au = CGPoint(x: ax / aLength, y: ay / aLength)
        let bu = CGPoint(x: bx / bLength, y: by / bLength)
        let dot = (au.y * bu.y).addingProduct(au.x, bu.x)
        let angle = CGFloat(acos(Double(min(1, max(-1, dot)))))
        let sign: CGFloat = cross > 0 ? 1 : -1
        let cosineAngle = cos(Double(angle))
        let distance = radius * CGFloat(cosineAngle == -1 ? tan(Double(angle / 2)) :
                                                       sin(Double(angle)) / (1 + cosineAngle))
        // Place the circle in the incoming line's frame. Then traverse it
        // using the radial angle, retaining the direction's signed zero.
        var bearing = CGFloat(atan2(Double(ay), Double(ax)))
        if bearing < 0 { bearing += 2 * .pi }
        let bearingX = CGFloat(cos(Double(bearing))), bearingY = CGFloat(sin(Double(bearing)))
        let center = CGPoint(x: corner.x + (-sign * radius * bearingY).addingProduct(-distance, bearingX),
                             y: corner.y + (sign * radius * bearingX).addingProduct(-distance, bearingY))
        let initialAngle = bearing - sign * .pi / 2
        let startAngle = CGFloat(atan2(Double(-sign * ax), Double(sign * ay)))
        let cosine = CGFloat(cos(Double(startAngle))), sine = CGFloat(sin(Double(startAngle)))
        var radial = CGPoint(x: cosine, y: sine)
        var point = CGPoint(x: center.x + radius * CGFloat(cos(Double(initialAngle))),
                            y: center.y + radius * CGFloat(sin(Double(initialAngle))))
        let initial = point
        var result = PathCore(elements: [.move(point)])
        var remaining = angle
        let quarter = CGFloat.pi / 2
        while remaining > 0 {
            let step = min(quarter, remaining)
            if step < quarter && cos(Double(step)) == 1 && result.elements.count > 1 { break }
            let nextRadial: CGPoint
            if step == quarter {
                nextRadial = CGPoint(x: -sign * radial.y, y: sign * radial.x)
            } else {
                let x = CGFloat(cos(Double(sign * angle))), y = CGFloat(sin(Double(sign * angle)))
                nextRadial = CGPoint(x: (-y * sine).addingProduct(x, cosine),
                                     y: (y * cosine).addingProduct(x, sine))
            }
            let next = CGPoint(x: initial.x + radius * (nextRadial.x - cosine),
                               y: initial.y + radius * (nextRadial.y - sine))
            let half = Double(step / 2)
            let factor: CGFloat
            if step == quarter {
                factor = sign * 0.5522847498
            } else if cos(half) == 1 {
                factor = sign * CGFloat(4.0 / 3.0 * tan(half / 2))
            } else {
                factor = sign * CGFloat(4 * (1 - cos(half)) / (3 * sin(half)))
            }
            let control1 = CGPoint(x: point.x.addingProduct(factor, -radius * radial.y),
                                   y: point.y.addingProduct(factor, radius * radial.x))
            let control2 = CGPoint(x: next.x.addingProduct(factor, radius * nextRadial.y),
                                   y: next.y.addingProduct(-factor, radius * nextRadial.x))
            result.elements.append(.cubic(control1: control1, control2: control2, end: next))
            radial = nextRadial
            point = next
            remaining -= step
        }
        return result
    }

    static func valueRoundedRectangle(_ rect: CGRect, radiusX: CGFloat, radiusY: CGFloat) -> PathCore {
        if radiusX.isNaN || radiusY.isNaN {
            return roundedRectangle(rect, radiusX: radiusX, radiusY: radiusY, allowingNonfiniteRadii: true)
        }
        let rx = min(radiusX, rect.width / 2), ry = min(radiusY, rect.height / 2)
        guard rx > 0, ry > 0 else { return rectangle(rect) }
        let width = rect.width / rx, height = rect.height / ry
        guard width.isFinite, height.isFinite else {
            return roundedRectangle(rect, radiusX: rx, radiusY: ry)
        }
        var path = PathCore(elements: [.move(CGPoint(x: width, y: height / 2))])
        let corners = [CGPoint(x: width, y: height), CGPoint(x: 0, y: height),
                       .zero, CGPoint(x: width, y: 0)]
        for i in corners.indices {
            // Tangencies remain quarter circles even when a clamped radius
            // consumes an entire side.
            let previous = corners[(i + 3) % 4]
            let next = corners[(i + 1) % 4]
            let arc = tangentArc(from: previous, corner: corners[i], to: next, radius: 1)
            path.elements.append(.line(arc.elements[0].pointList[0]))
            path.elements += arc.elements.dropFirst()
        }
        path.elements.append(.close)
        return path.applying(CGAffineTransform(a: rx, b: 0, c: 0, d: ry, tx: rect.minX, ty: rect.minY))
    }

}

extension PathCore {
    static func pointBounds(_ points: [CGPoint]) -> CGRect {
        guard let first = points.first else { return .null }
        var minX = first.x, maxX = first.x, minY = first.y, maxY = first.y
        for point in points.dropFirst() {
            if point.x < minX { minX = point.x }
            if point.x > maxX { maxX = point.x }
            if point.y < minY { minY = point.y }
            if point.y > maxY { maxY = point.y }
        }
        return CGRect(x: minX, y: minY,
                      width: minX == maxX || (minX.isNaN && maxX.isNaN) ? 0 : maxX - minX,
                      height: minY == maxY || (minY.isNaN && maxY.isNaN) ? 0 : maxY - minY)
    }

    var valueCurveBounds: CGRect {
        var points: [CGPoint] = []
        var current = CGPoint.zero
        var start = CGPoint.zero
        for element in elements {
            switch element {
            case .move(let p):
                current = p
                start = p
                points.append(p)
            case .line(let p):
                current = p
                points.append(p)
            case .close:
                current = start
            case .quad(let c, let p):
                points += Self.valueExtrema([current, c, p])
                current = p
            case .cubic(let a, let b, let p):
                points += Self.valueExtrema([current, a, b, p])
                current = p
            }
        }
        return Self.pointBounds(points)
    }

    private static func valueExtrema(_ points: [CGPoint]) -> [CGPoint] {
        var result = [points[0], points.last!]
        guard points.allSatisfy({ $0.x.isFinite && $0.y.isFinite }) else { return result }
        // p(t) = ((a t + b) t + c) t + d
        func coefficients(_ v: [CGFloat]) -> (a: CGFloat, b: CGFloat, c: CGFloat, d: CGFloat) {
            if v.count == 3 { return (0, (v[2] - v[1]) - (v[1] - v[0]), 2 * (v[1] - v[0]), v[0]) }
            let c = 3 * (v[1] - v[0])
            let b = 3 * (v[2] - v[1]) - c
            return (v[3] - v[0] - c - b, b, c, v[0])
        }
        let x = coefficients(points.map { $0.x }), y = coefficients(points.map { $0.y })
        // Zeros of the derivative, or nil when it overflows. Taking q/A and C/q never
        // subtracts nearly equal terms, however small the leading coefficient is.
        func roots(_ p: (a: CGFloat, b: CGFloat, c: CGFloat, d: CGFloat)) -> [CGFloat]? {
            let a = 3 * p.a, b = 2 * p.b, c = p.c
            guard a.isFinite, b.isFinite, c.isFinite else { return nil }
            if a == 0 { return b == 0 ? [] : [-c / b] }
            let discriminant = b * b - 4 * a * c
            guard discriminant.isFinite else { return nil }
            guard discriminant >= 0 else { return [] }
            let root = CGFloat(sqrt(Double(discriminant)))
            let q = -(b + (b < 0 ? -root : root)) / 2
            return [q / a, c / q]
        }
        guard let xr = roots(x), let yr = roots(y) else {
            return Bezier(points: points).extremePoints
        }
        func evaluate(_ p: (a: CGFloat, b: CGFloat, c: CGFloat, d: CGFloat), _ t: CGFloat) -> CGFloat {
            p.d.addingProduct(t, p.c.addingProduct(t, p.b.addingProduct(t, p.a)))
        }
        // An extremum rounded within one machine epsilon of an endpoint is
        // indistinguishable from the endpoint at the parameter's precision.
        for t in xr + yr where t > CGFloat.ulpOfOne && t < 1 - CGFloat.ulpOfOne {
            result.append(CGPoint(x: evaluate(x, t), y: evaluate(y, t)))
        }
        return result
    }
}
