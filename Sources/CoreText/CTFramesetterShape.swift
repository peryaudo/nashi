// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
internal import NashiRuntime

/// The room a path leaves for lines (docs/spec/CoreText/Typesetter.md, frames in other paths).
internal struct PathShape {
    private let edges: [(a: CGPoint, b: CGPoint)]
    // The heights at which an edge starts, ends or crosses another one.
    private let turns: [CGFloat]

    /// The edges are the segments the path draws: an open subpath gets no closing one. A curve is
    /// the chords of its flattening.
    init(_ path: CGPath) {
        var edges: [(a: CGPoint, b: CGPoint)] = []
        var start = CGPoint.zero, current = CGPoint.zero
        path.flattened(threshold: 0.5).applyWithBlock { pointer in
            let element = pointer.pointee
            switch element.type {
            case .moveToPoint:
                start = element.points[0]
                current = start
            case .closeSubpath:
                edges.append((current, start))
                current = start
            default:
                edges.append((current, element.points[0]))
                current = element.points[0]
            }
        }
        self.edges = edges.filter { $0.a.y != $0.b.y }
        var turns = edges.flatMap { [$0.a.y, $0.b.y] }
        for (index, first) in self.edges.enumerated() {
            for second in self.edges[(index + 1)...] {
                if let y = Self.crossing(first, second) { turns.append(y) }
            }
        }
        self.turns = Set(turns).sorted()
    }

    private static func crossing(_ first: (a: CGPoint, b: CGPoint), _ second: (a: CGPoint, b: CGPoint)) -> CGFloat? {
        let r = CGPoint(x: first.b.x - first.a.x, y: first.b.y - first.a.y)
        let s = CGPoint(x: second.b.x - second.a.x, y: second.b.y - second.a.y)
        let cross = r.x * s.y - r.y * s.x
        guard cross != 0 else { return nil }
        let gap = CGPoint(x: second.a.x - first.a.x, y: second.a.y - first.a.y)
        let t = (gap.x * s.y - gap.y * s.x) / cross
        let u = (gap.x * r.y - gap.y * r.x) / cross
        return t > 0 && t < 1 && u > 0 && u < 1 ? first.a.y + t * r.y : nil
    }

    private static func x(_ edge: (a: CGPoint, b: CGPoint), _ y: CGFloat) -> CGFloat {
        edge.a.x + (edge.b.x - edge.a.x) * (y - edge.a.y) / (edge.b.y - edge.a.y)
    }

    /// The stretches of x, from left to right, that lie inside the path at every height from
    /// `bottom` to `top`. They fill by the even-odd rule; where an open subpath leaves an odd
    /// number of edges, the pairs counted from either end are filled.
    func spans(from bottom: CGFloat, to top: CGFloat, member: String)
        -> [(minX: CGFloat, maxX: CGFloat)] {
        let cuts = [bottom] + turns.filter { $0 > bottom && $0 < top } + [top]
        var result: [(minX: CGFloat, maxX: CGFloat)]?
        for (low, high) in zip(cuts, cuts.dropFirst()) {
            let middle = (low + high) / 2
            let crossed = edges.filter { min($0.a.y, $0.b.y) < middle && max($0.a.y, $0.b.y) > middle }
                .sorted { Self.x($0, middle) < Self.x($1, middle) }
            // Only one edge and three are observed.
            let odd = crossed.count % 2 != 0
            guard !odd || crossed.count <= 3 else { nashiUnimplemented(member) }
            let starts = odd && crossed.count == 3 ? [0, 1] : Array(stride(from: 0, to: crossed.count - 1, by: 2))
            let slab = starts.map { index in
                (minX: max(Self.x(crossed[index], low), Self.x(crossed[index], high)),
                 maxX: min(Self.x(crossed[index + 1], low), Self.x(crossed[index + 1], high)))
            }
            result = result.map { held in
                held.flatMap { old in
                    slab.map { (minX: max(old.minX, $0.minX), maxX: min(old.maxX, $0.maxX)) }
                }
            } ?? slab
            result?.removeAll { !($0.maxX > $0.minX) }
        }
        return (result ?? []).sorted { $0.minX < $1.minX }
    }

    /// Whether the path is one rectangle with sides along the axes, however it was drawn.
    static func isRectangle(_ path: CGPath) -> Bool {
        var points: [CGPoint] = []
        var closed = false
        var plain = true
        path.applyWithBlock { pointer in
            let element = pointer.pointee
            switch element.type {
            case .moveToPoint where points.isEmpty, .addLineToPoint where !closed:
                points.append(element.points[0])
            case .closeSubpath where !closed: closed = true
            default: plain = false
            }
        }
        if points.count == 5 && points[4] == points[0] { points.removeLast() }
        guard plain, closed, points.count == 4 else { return false }
        let bounds = path.boundingBox
        let corners = [CGPoint(x: bounds.minX, y: bounds.minY), CGPoint(x: bounds.maxX, y: bounds.minY),
                       CGPoint(x: bounds.maxX, y: bounds.maxY), CGPoint(x: bounds.minX, y: bounds.maxY)]
        let sides = zip(points, points.dropFirst() + [points[0]])
        return corners.allSatisfy(points.contains) && sides.allSatisfy { $0.x == $1.x || $0.y == $1.y }
    }
}
