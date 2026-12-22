// SPDX-License-Identifier: Apache-2.0

import Glibc

extension PathCore {
    // The result is a winding-fill outline. Caps, joins and straight segments
    // have positive orientation, so they unite. Where a curve is tighter than
    // half the width its sweep turns back with the other sign and cancels what
    // it crosses, in any subpath (Stroke U22 and U44).
    func stroked(width: CGFloat, cap: CGLineCap, join: CGLineJoin,
                 miterLimit: CGFloat, tolerance: CGFloat = 1 / 64) -> PathCore {
        precondition(tolerance.isFinite && tolerance > 0)
        return Self.outline(of: finiteContours.flattened(tolerance: tolerance), width: width,
                            cap: cap, join: join, miterLimit: miterLimit)
    }

    private static func outline(of contours: [Polyline], width: CGFloat, cap: CGLineCap,
                                join: CGLineJoin, miterLimit: CGFloat) -> PathCore {
        precondition(width.isFinite && width >= 0 && miterLimit.isFinite)
        precondition([CGLineCap.butt, .round, .square].contains(cap))
        precondition([CGLineJoin.miter, .round, .bevel].contains(join))
        guard width > 0 else { return PathCore() }
        let radius = width / 2
        var result = PathCore()

        func polygon(_ points: [CGPoint]) {
            guard let first = points.first else { return }
            result.elements.append(.move(first))
            result.elements += points.dropFirst().map { .line($0) }
            result.elements.append(.close)
        }
        func disc(_ p: CGPoint) {
            result.elements += PathCore.ellipse(CGRect(x: p.x - radius, y: p.y - radius,
                                                       width: width, height: width)).elements
        }
        func sector(_ p: CGPoint, from direction: CGPoint, sweep: CGFloat) {
            var arc = PathCore(elements: [.move(p)])
            arc.addArc(center: p, radiusX: radius, radiusY: radius,
                       start: CGFloat(atan2(Double(direction.y), Double(direction.x))), sweep: sweep)
            arc.elements.append(.close)
            result.elements += arc.elements
        }
        func endCap(_ p: CGPoint, direction: CGPoint) {
            if cap == .round { sector(p, from: direction.left * -1, sweep: .pi) }
            if cap == .square {
                let normal = direction.left * radius
                let extensionVector = direction * radius
                polygon([p - normal, p + extensionVector - normal,
                         p + extensionVector + normal, p + normal])
            }
        }
        func corner(_ p: CGPoint, incoming: CGPoint, outgoing: CGPoint) {
            let turn = incoming.cross(outgoing)
            let dot = incoming.x * outgoing.x + incoming.y * outgoing.y
            if join == .round {
                if turn > 0 {
                    sector(p, from: incoming.left * -1, sweep: CGFloat(atan2(Double(turn), Double(dot))))
                } else if turn < 0 {
                    sector(p, from: outgoing.left, sweep: CGFloat(atan2(Double(-turn), Double(dot))))
                } else if dot < 0 {
                    sector(p, from: incoming.left * -1, sweep: .pi)
                }
                return
            }
            guard turn != 0 else { return }
            let side: CGFloat = turn > 0 ? -1 : 1
            let a = incoming.left * (side * radius)
            let b = outgoing.left * (side * radius)
            // Intersection of the two outer offset lines. The ratio of
            // its distance from the vertex to the radius is the miter ratio.
            let bisector = (incoming.left + outgoing.left) * side
            let length = bisector.magnitude
            var points = [p, p + a]
            if join == .miter && length > 0 && 2 / length <= miterLimit {
                points.append(p + bisector * (2 * radius / (length * length)))
            }
            points.append(p + b)
            polygon(turn > 0 ? points : Array(points.reversed()))
        }

        for contour in contours {
            var points: [CGPoint] = []
            var smooth: [Bool] = []
            for (index, point) in contour.points.enumerated() {
                if points.last != point {
                    points.append(point)
                    smooth.append(contour.smooth.contains(index))
                } else if contour.smooth.contains(index) {
                    smooth[smooth.count - 1] = true
                }
            }
            if contour.closed && points.count > 1 && points.last == points.first {
                points.removeLast()
                smooth.removeLast()
            }
            guard let first = points.first else { continue }
            if points.count == 1 {
                // A move alone has no stroke. A zero-length segment or
                // explicit close has cap geometry (Stroke memo U18).
                if contour.closed || contour.points.count > 1 {
                    if cap == .round { disc(first) }
                    if cap == .square {
                        let r = radius * CGFloat(2.0.squareRoot())
                        polygon([first + CGPoint(x: r, y: 0), first + CGPoint(x: 0, y: r),
                                 first - CGPoint(x: r, y: 0), first - CGPoint(x: 0, y: r)])
                    }
                }
                continue
            }
            let ends = Array(points.dropFirst()) + (contour.closed ? [first] : [])
            let directions = zip(points, ends).map { a, b in (b - a).unit }
            // Along a curve the line is what its normal sweeps, so a radius
            // of curvature below half the width leaves a hole (Stroke U22).
            func isSmooth(_ index: Int) -> Bool {
                guard smooth[index], contour.closed || (index > 0 && index < directions.count) else { return false }
                let a = directions[(index + directions.count - 1) % directions.count], b = directions[index]
                return a.x * b.x + a.y * b.y > 0
            }
            func normal(at point: Int, segment: Int) -> CGPoint {
                guard isSmooth(point) else { return directions[segment].left * radius }
                let previous = directions[(point + directions.count - 1) % directions.count]
                return (previous + directions[point]).unit.left * radius
            }
            for (index, direction) in directions.enumerated() {
                let a = points[index], b = ends[index]
                let start = normal(at: index, segment: index)
                let end = normal(at: (index + 1) % points.count, segment: index)
                polygon([a - start, b - end, b + end, a + start])
                if index > 0 && !isSmooth(index) {
                    corner(a, incoming: directions[index - 1], outgoing: direction)
                }
            }
            if contour.closed {
                if !isSmooth(0) { corner(first, incoming: directions.last!, outgoing: directions[0]) }
            } else {
                endCap(first, direction: directions[0] * -1)
                endCap(points.last!, direction: directions.last!)
            }
        }
        return result
    }

    // The outline of this path's dashed stroke. A square cap on a dash of no
    // length follows the direction of the path (Stroke U25).
    func strokedDashes(lengths: [CGFloat], phase: CGFloat, width: CGFloat, cap: CGLineCap,
                       join: CGLineJoin, miterLimit: CGFloat, tolerance: CGFloat) -> PathCore {
        var squares = PathCore()
        let radius = width / 2
        let square: (CGPoint, CGPoint) -> Void = { p, direction in
            let along = direction * radius, across = direction.left * radius
            squares.elements += [.move(p - along - across), .line(p + along - across),
                                 .line(p + along + across), .line(p - along + across), .close]
        }
        let contours = dashContours(lengths: lengths, phase: phase, tolerance: tolerance,
                                    zeroDash: cap == .square && width > 0 ? square : nil)
            ?? finiteContours.flattened(tolerance: tolerance)
        var result = Self.outline(of: contours, width: width, cap: cap, join: join,
                                  miterLimit: miterLimit)
        result.elements += squares.elements
        return result
    }

    func dashed(lengths: [CGFloat], phase: CGFloat, tolerance: CGFloat = 1 / 64) -> PathCore {
        guard let contours = dashContours(lengths: lengths, phase: phase, tolerance: tolerance)
        else { return self }
        return PathCore(elements: contours.flatMap { contour in
            [.move(contour.points[0])] + contour.points.dropFirst().map { .line($0) }
        })
    }

    // Cut each flattened contour independently, retaining vertices inside
    // a painted interval so subsequent stroking joins them. A non-solid dashed closed
    // contour keeps open ends at its seam, even if one interval traverses
    // the entire perimeter (Stroke U30 and PathDerived U24). Nil is a solid line.
    // A given `zeroDash` takes each dash of no length, with the path's
    // direction there, in place of a zero-length segment in the result.
    private func dashContours(lengths: [CGFloat], phase: CGFloat, tolerance: CGFloat,
                              zeroDash: ((CGPoint, CGPoint) -> Void)? = nil) -> [Polyline]? {
        precondition(phase.isFinite && tolerance.isFinite && tolerance > 0)
        precondition(lengths.allSatisfy { $0.isFinite && $0 >= 0 })
        guard !lengths.isEmpty else { return nil }
        let pattern = lengths.count.isMultiple(of: 2) ? lengths : lengths + lengths
        let period = pattern.reduce(0, +)
        precondition(period.isFinite && period > 0)
        if pattern.indices.allSatisfy({ $0.isMultiple(of: 2) || pattern[$0] == 0 }) { return nil }
        var offset = phase.truncatingRemainder(dividingBy: period)
        if offset < 0 { offset += period }
        var initial = 0
        while offset > 0 && offset >= pattern[initial] {
            offset -= pattern[initial]
            initial = (initial + 1) % pattern.count
        }
        var result: [Polyline] = []
        for contour in finiteContours.flattened(tolerance: tolerance) {
            guard let first = contour.points.first else { continue }
            let ends = Array(contour.points.dropFirst()) + (contour.closed ? [first] : [])
            var index = initial
            var remaining = pattern[index] - offset
            var painting = false
            func advance(at point: CGPoint, direction: CGPoint) {
                while remaining == 0 {
                    if index.isMultiple(of: 2) && !painting {
                        if let zeroDash { zeroDash(point, direction) }
                        else { result.append(Polyline(points: [point, point], closed: false)) }
                    }
                    index = (index + 1) % pattern.count
                    remaining = pattern[index]
                    if !index.isMultiple(of: 2) && remaining > 0 { painting = false }
                }
            }
            for (segment, (a, b)) in zip(contour.points, ends).enumerated() {
                let delta = b - a
                let length = delta.magnitude
                precondition(length.isFinite)
                guard length > 0 else { continue }
                var position: CGFloat = 0
                advance(at: a, direction: delta.unit)
                while position < length {
                    let step = min(remaining, length - position)
                    let next = position + step
                    precondition(next > position, "Dash length is below coordinate precision")
                    let start = a + delta * (position / length)
                    let end = next == length ? b : a + delta * (next / length)
                    if index.isMultiple(of: 2) {
                        if !painting { result.append(Polyline(points: [start], closed: false)) }
                        result[result.count - 1].points.append(end)
                        if next == length && contour.smooth.contains((segment + 1) % contour.points.count) {
                            result[result.count - 1].smooth.insert(result[result.count - 1].points.count - 1)
                        }
                        painting = true
                    }
                    position = next
                    remaining -= step
                    advance(at: end, direction: delta.unit)
                }
            }
        }
        return result
    }
}

extension CGPoint {
    static func + (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x + b.x, y: a.y + b.y) }
    static func - (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x - b.x, y: a.y - b.y) }
    static func * (a: CGPoint, b: CGFloat) -> CGPoint { CGPoint(x: a.x * b, y: a.y * b) }
    var left: CGPoint { CGPoint(x: -y, y: x) }
    var magnitude: CGFloat { CGFloat(hypot(Double(x), Double(y))) }
    var unit: CGPoint {
        let length = magnitude
        precondition(length.isFinite && length > 0)
        return CGPoint(x: x / length, y: y / length)
    }
    func cross(_ other: CGPoint) -> CGFloat { x * other.y - y * other.x }
}
