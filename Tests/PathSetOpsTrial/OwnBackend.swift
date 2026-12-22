// SPDX-License-Identifier: Apache-2.0
// A prototype of set operations written for Nashi, in CGFloat arithmetic on Bezier segments:
// cut every segment where it meets another, keep the pieces that separate inside from outside,
// and join them into contours with the inside on the left.
import CoreGraphics
import Foundation

private typealias Curve = [CGPoint]  // 2 to 4 control points

private func mix(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
    CGPoint(x: a.x * (1 - t) + b.x * t, y: a.y * (1 - t) + b.y * t)
}
private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }

private func value(_ c: Curve, _ t: CGFloat) -> CGPoint {
    var p = c
    while p.count > 1 { p = (1..<p.count).map { mix(p[$0 - 1], p[$0], t) } }
    return p[0]
}

private func split(_ c: Curve, _ t: CGFloat) -> (Curve, Curve) {
    var p = c, left: Curve = [], right: Curve = []
    while !p.isEmpty {
        left.append(p[0])
        right.insert(p[p.count - 1], at: 0)
        p = (1..<max(p.count, 1)).map { mix(p[$0 - 1], p[$0], t) }
    }
    return (left, right)
}

private func part(_ c: Curve, _ t0: CGFloat, _ t1: CGFloat) -> Curve {
    var result = t1 < 1 ? split(c, t1).0 : c
    if t0 > 0 { result = split(result, t0 / t1).1 }
    return result
}

// The parameters where x or y turns; between them a segment is monotone in both.
private func turns(_ c: Curve) -> [CGFloat] {
    var result: [CGFloat] = [0, 1]
    for coordinate in [{ (p: CGPoint) in p.x }, { (p: CGPoint) in p.y }] {
        let v = c.map(coordinate)
        var roots: [CGFloat] = []
        if v.count == 3 {
            let d = v[0] - 2 * v[1] + v[2]
            if d != 0 { roots = [(v[0] - v[1]) / d] }
        } else if v.count == 4 {
            let a = -v[0] + 3 * v[1] - 3 * v[2] + v[3], b = 2 * (v[0] - 2 * v[1] + v[2]), k = v[1] - v[0]
            if abs(a) < 1e-12 * (abs(b) + abs(k)) {
                if b != 0 { roots = [-k / b] }
            } else if b * b - 4 * a * k > 0 {
                let s = (b * b - 4 * a * k).squareRoot()
                roots = [(-b + s) / (2 * a), (-b - s) / (2 * a)]
            }
        }
        result += roots.filter { $0 > 1e-9 && $0 < 1 - 1e-9 }
    }
    return result.sorted()
}

private struct Hit { var s: CGFloat, t: CGFloat }

private func lineHits(_ a: Curve, _ b: Curve, _ eps: CGFloat) -> [Hit] {
    let d = CGPoint(x: a[1].x - a[0].x, y: a[1].y - a[0].y), e = CGPoint(x: b[1].x - b[0].x, y: b[1].y - b[0].y)
    let w = CGPoint(x: b[0].x - a[0].x, y: b[0].y - a[0].y)
    let det = d.x * e.y - d.y * e.x, ld = hypot(d.x, d.y), le = hypot(e.x, e.y)
    if ld == 0 || le == 0 { return [] }
    if abs(det) > 1e-12 * ld * le {
        let s = (w.x * e.y - w.y * e.x) / det, t = (w.x * d.y - w.y * d.x) / det
        let slack = eps / min(ld, le)
        return s >= -slack && s <= 1 + slack && t >= -slack && t <= 1 + slack ? [Hit(s: min(max(s, 0), 1), t: min(max(t, 0), 1))] : []
    }
    if abs(w.x * d.y - w.y * d.x) / ld > eps { return [] }
    // Collinear: each end that lies on the other segment cuts it.
    var hits: [Hit] = []
    for (i, q) in b.enumerated() {
        let s = ((q.x - a[0].x) * d.x + (q.y - a[0].y) * d.y) / (ld * ld)
        if s >= 0, s <= 1 { hits.append(Hit(s: s, t: CGFloat(i))) }
    }
    for (i, q) in a.enumerated() {
        let t = ((q.x - b[0].x) * e.x + (q.y - b[0].y) * e.y) / (le * le)
        if t >= 0, t <= 1 { hits.append(Hit(s: CGFloat(i), t: t)) }
    }
    return hits
}

private func box(_ c: Curve) -> (CGFloat, CGFloat, CGFloat, CGFloat) {
    let x = c.map(\.x), y = c.map(\.y)
    return (x.min()!, y.min()!, x.max()!, y.max()!)
}

private func curveHits(_ a: Curve, _ b: Curve, _ eps: CGFloat) -> [Hit] {
    if a.count == 2 && b.count == 2 { return lineHits(a, b, eps) }
    if a == b || a == b.reversed() { return [] }
    var hits: [Hit] = []
    var budget = 20000
    func visit(_ p: Curve, _ s0: CGFloat, _ s1: CGFloat, _ q: Curve, _ t0: CGFloat, _ t1: CGFloat) {
        budget -= 1
        let m = box(p), n = box(q)
        if budget < 0 || m.0 > n.2 + eps || n.0 > m.2 + eps || m.1 > n.3 + eps || n.1 > m.3 + eps { return }
        let sizeP = max(m.2 - m.0, m.3 - m.1), sizeQ = max(n.2 - n.0, n.3 - n.1)
        if max(sizeP, sizeQ) < eps * 1000 {
            var s = (s0 + s1) / 2, t = (t0 + t1) / 2
            for _ in 0..<30 {
                let f = value(a, s), g = value(b, t), h: CGFloat = 1e-7
                let da = CGPoint(x: (value(a, s + h).x - value(a, s - h).x) / (2 * h), y: (value(a, s + h).y - value(a, s - h).y) / (2 * h))
                let db = CGPoint(x: (value(b, t + h).x - value(b, t - h).x) / (2 * h), y: (value(b, t + h).y - value(b, t - h).y) / (2 * h))
                let det = da.y * db.x - da.x * db.y
                if det == 0 { break }
                let ds = ((f.x - g.x) * db.y - (f.y - g.y) * db.x) / det, dt = ((f.x - g.x) * da.y - (f.y - g.y) * da.x) / det
                if abs(ds) > 0.01 || abs(dt) > 0.01 { break }
                s += ds
                t += dt
            }
            s = min(max(s, 0), 1)
            t = min(max(t, 0), 1)
            if distance(value(a, s), value(b, t)) <= eps * 10, !hits.contains(where: { abs($0.s - s) < 1e-5 && abs($0.t - t) < 1e-5 }) {
                hits.append(Hit(s: s, t: t))
            }
            return
        }
        if sizeP >= sizeQ {
            let (l, r) = split(p, 0.5), mid = (s0 + s1) / 2
            visit(l, s0, mid, q, t0, t1)
            visit(r, mid, s1, q, t0, t1)
        } else {
            let (l, r) = split(q, 0.5), mid = (t0 + t1) / 2
            visit(p, s0, s1, l, t0, mid)
            visit(p, s0, s1, r, mid, t1)
        }
    }
    visit(a, 0, 1, b, 0, 1)
    return hits
}

private struct Source {
    var curve: Curve
    var operand: Int
    var subpath: Int
    var cuts: [CGFloat] = []  // where it meets something
}

private struct Subpath {
    var curves: [Curve] = []
    var closed = false
}

private func subpaths(_ path: [Element], closing: Bool) -> [Subpath] {
    var result: [Subpath] = []
    var current = CGPoint.zero, start = CGPoint.zero
    func line(_ from: CGPoint, _ to: CGPoint) {
        if from != to, !result.isEmpty { result[result.count - 1].curves.append([from, to]) }
    }
    for e in path {
        switch e.verb {
        case 0:
            if closing { line(current, start) }
            current = e.points[0]
            start = current
            result.append(Subpath())
        case 4:
            line(current, start)
            if !result.isEmpty { result[result.count - 1].closed = true }
            current = start
        default:
            let curve = [current] + e.points
            if curve.count > 2 { if !result.isEmpty { result[result.count - 1].curves.append(curve) } } else { line(current, e.points[0]) }
            current = e.points.last!
        }
    }
    if closing { line(current, start) }
    return result.filter { !$0.curves.isEmpty }
}

// The signed number of times the operand winds around q: crossings of the ray to the right.
private func winding(_ monotone: [Curve], _ q: CGPoint) -> Int {
    var sum = 0
    for c in monotone {
        let y0 = c[0].y, y1 = c[c.count - 1].y
        let up = y0 <= q.y && q.y < y1, down = y1 <= q.y && q.y < y0
        if !up && !down { continue }
        var low: CGFloat = 0, high: CGFloat = 1
        for _ in 0..<60 {
            let mid = (low + high) / 2
            if (value(c, mid).y < q.y) == up { low = mid } else { high = mid }
        }
        if value(c, low).x > q.x { sum += up ? 1 : -1 }
    }
    return sum
}

private func monotonePieces(_ curves: [Curve]) -> [Curve] {
    curves.flatMap { c -> [Curve] in
        let t = turns(c)
        return (1..<t.count).map { part(c, t[$0 - 1], t[$0]) }
    }
}

private struct Piece {
    var curve: Curve
    var source: Int
    var t0: CGFloat, t1: CGFloat
    var from: Int, to: Int  // vertex numbers
}

private func cut(_ sources: inout [Source], _ eps: CGFloat) -> [Piece] {
    let monotone = sources.map { turns($0.curve) }
    for i in sources.indices {
        for j in i..<sources.count {
            for a in 1..<monotone[i].count {
                for b in 1..<monotone[j].count where i != j || b > a {
                    let a0 = monotone[i][a - 1], a1 = monotone[i][a], b0 = monotone[j][b - 1], b1 = monotone[j][b]
                    for hit in curveHits(part(sources[i].curve, a0, a1), part(sources[j].curve, b0, b1), eps) {
                        let s = a0 + (a1 - a0) * hit.s, t = b0 + (b1 - b0) * hit.t
                        if i == j && abs(s - t) < 1e-6 { continue }  // where two monotone parts join
                        sources[i].cuts.append(s)
                        sources[j].cuts.append(t)
                    }
                }
            }
        }
    }
    var vertices: [CGPoint] = []
    func vertex(_ p: CGPoint) -> Int {
        if let found = vertices.firstIndex(where: { distance($0, p) <= eps * 10 }) { return found }
        vertices.append(p)
        return vertices.count - 1
    }
    var pieces: [Piece] = []
    for (i, source) in sources.enumerated() {
        var t: [CGFloat] = [0]
        for c in source.cuts.sorted() where c > t.last! + 1e-9 && c < 1 - 1e-9 { t.append(c) }
        t.append(1)
        for k in 1..<t.count {
            var curve = part(source.curve, t[k - 1], t[k])
            let from = vertex(curve[0]), to = vertex(curve[curve.count - 1])
            if from == to && distance(curve[0], value(curve, 0.5)) <= eps * 10 { continue }
            curve[0] = vertices[from]
            curve[curve.count - 1] = vertices[to]
            pieces.append(Piece(curve: curve, source: i, t0: t[k - 1], t1: t[k], from: from, to: to))
        }
    }
    return pieces
}

private func reversed(_ p: Piece) -> Piece {
    Piece(curve: p.curve.reversed(), source: p.source, t0: p.t1, t1: p.t0, from: p.to, to: p.from)
}

// Appends the segments of a chain, joining parts of one segment and straight runs of lines.
private func emit(_ chain: [Piece], closed: Bool, _ sources: [Source], _ eps: CGFloat, _ output: inout [Element]) {
    var curves: [Curve] = []
    var last: Piece? = nil
    for piece in chain {
        if let previous = last, previous.source == piece.source, abs(previous.t1 - piece.t0) < 1e-9 {
            var joined = piece
            joined.t0 = previous.t0
            let c = sources[piece.source].curve
            var whole = part(c, min(joined.t0, joined.t1), max(joined.t0, joined.t1))
            if joined.t0 > joined.t1 { whole.reverse() }
            whole[0] = curves[curves.count - 1][0]
            whole[whole.count - 1] = piece.curve.last!
            curves[curves.count - 1] = whole
            last = joined
        } else {
            curves.append(piece.curve)
            last = piece
        }
    }
    func straight(_ a: Curve, _ b: Curve) -> Bool {
        if a.count != 2 || b.count != 2 { return false }
        let u = CGPoint(x: a[1].x - a[0].x, y: a[1].y - a[0].y), v = CGPoint(x: b[1].x - b[0].x, y: b[1].y - b[0].y)
        return abs(u.x * v.y - u.y * v.x) <= eps * hypot(u.x, u.y) && u.x * v.x + u.y * v.y > 0
    }
    var i = 1
    while i < curves.count {
        if straight(curves[i - 1], curves[i]) {
            curves[i - 1][1] = curves[i][1]
            curves.remove(at: i)
        } else {
            i += 1
        }
    }
    if closed {
        if curves.count > 2, straight(curves[curves.count - 1], curves[0]) {
            curves[0][0] = curves[curves.count - 1][0]
            curves.removeLast()
        }
        // Start at the highest vertex, the rightmost of several.
        if let start = curves.indices.max(by: { (curves[$0][0].y, curves[$0][0].x) < (curves[$1][0].y, curves[$1][0].x) }) {
            curves = Array(curves[start...] + curves[..<start])
        }
    }
    guard let first = curves.first else { return }
    output.append(Element(verb: 0, points: [first[0]]))
    for (k, curve) in curves.enumerated() {
        if closed && k == curves.count - 1 && curve.count == 2 && curve[1] == first[0] { break }
        output.append(Element(verb: curve.count - 1, points: Array(curve.dropFirst())))
    }
    if closed { output.append(Element(verb: 4, points: [])) }
}

func backend(_ op: Op, _ a: [Element], _ b: [Element], _ evenOdd: Bool) -> [Element] {
    for point in (a + b).flatMap(\.points) where !point.x.isFinite || !point.y.isFinite { exit(4) }
    let extent = max((a + b).flatMap(\.points).map { max(abs($0.x), abs($0.y)) }.max() ?? 1, 1e-300)
    let eps = extent * 1e-12
    let lines = op == .lineIntersection || op == .lineSubtracting
    let first = subpaths(a, closing: !lines), second = subpaths(b, closing: true)
    var sources: [Source] = []
    for (operand, list) in [first, second].enumerated() {
        for (number, subpath) in list.enumerated() {
            sources += subpath.curves.map { Source(curve: $0, operand: operand, subpath: number) }
        }
    }
    let pieces = cut(&sources, eps)
    let regions = [first, second].map { monotonePieces($0.flatMap(\.curves)) }
    func filled(_ operand: Int, _ q: CGPoint) -> Bool {
        let w = winding(regions[operand], q)
        return evenOdd ? w & 1 != 0 : w != 0
    }
    var output: [Element] = []

    if lines {
        for (number, subpath) in first.enumerated() {
            let own = pieces.filter { sources[$0.source].operand == 0 && sources[$0.source].subpath == number }
            let kept = own.map { filled(1, value($0.curve, 0.5)) == (op == .lineIntersection) }
            if subpath.closed && kept.allSatisfy({ $0 }) {
                emit(own, closed: true, sources, eps, &output)
                continue
            }
            var run: [Piece] = []
            for (piece, keep) in zip(own, kept) {
                if keep {
                    run.append(piece)
                } else if !run.isEmpty {
                    emit(run, closed: false, sources, eps, &output)
                    run = []
                }
            }
            if !run.isEmpty { emit(run, closed: false, sources, eps, &output) }
        }
        return output
    }

    func inside(_ q: CGPoint) -> Bool {
        let x = filled(0, q), y = filled(1, q)
        switch op {
        case .union: return x || y
        case .intersection: return x && y
        case .subtracting: return x && !y
        case .symmetricDifference: return x != y
        default: return x
        }
    }
    var edges: [Piece] = []
    var seen: [Piece] = []
    for piece in pieces {
        let middle = value(piece.curve, 0.5)
        if seen.contains(where: { q in
            (q.from == piece.from && q.to == piece.to || q.from == piece.to && q.to == piece.from)
                && distance(value(q.curve, 0.5), middle) <= eps * 100
        }) { continue }
        seen.append(piece)
        let ahead = value(piece.curve, 0.5 + 1e-6), behind = value(piece.curve, 0.5 - 1e-6)
        let length = distance(ahead, behind)
        if length == 0 { continue }
        let step = extent * 4e-12
        let left = CGPoint(x: middle.x - (ahead.y - behind.y) / length * step, y: middle.y + (ahead.x - behind.x) / length * step)
        let right = CGPoint(x: 2 * middle.x - left.x, y: 2 * middle.y - left.y)
        let l = inside(left), r = inside(right)
        if l != r { edges.append(l ? piece : reversed(piece)) }
    }
    var used = [Bool](repeating: false, count: edges.count)
    func angle(_ from: CGPoint, _ to: CGPoint) -> CGFloat { atan2(to.y - from.y, to.x - from.x) }
    for start in edges.indices where !used[start] {
        var chain = [edges[start]]
        used[start] = true
        while chain.last!.to != chain[0].from {
            let end = chain.last!
            // Of the edges leaving the vertex, take the first one clockwise from the way back.
            let back = angle(end.curve.last!, value(end.curve, 0.999))
            var best: (CGFloat, Int)? = nil
            for k in edges.indices where !used[k] && edges[k].from == end.to {
                var turn = back - angle(edges[k].curve[0], value(edges[k].curve, 0.001))
                while turn <= 0 { turn += 2 * .pi }
                if best == nil || turn < best!.0 { best = (turn, k) }
            }
            guard let next = best?.1 else { break }
            chain.append(edges[next])
            used[next] = true
        }
        emit(chain, closed: true, sources, eps, &output)
    }
    return output
}
