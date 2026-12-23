// SPDX-License-Identifier: Apache-2.0

internal import CNashiClipper
import Glibc

// The set operations on the filled regions of paths, by Clipper2 on flattened
// curves (docs/spec/CoreGraphics/PathDerived.md, path-sets-trial.md). Every
// vertex carries a tag naming the chords it lies on, so that a run of edges on
// one curve is replaced by that part of the curve. An edge that names no curve
// stays the straight edge Clipper2 made, so a failed match only loses the curve,
// within the error of the chords.
//
// Coordinates are scaled by one power of two to below 2, which is exact and
// keeps products of huge and tiny operands finite.
struct PathSets {
    enum Operation {
        case union, intersection, difference, symmetricDifference

        fileprivate var clipper: NashiClipOperation {
            switch self {
            case .union: return NashiClipUnion
            case .intersection: return NashiClipIntersection
            case .difference: return NashiClipDifference
            case .symmetricDifference: return NashiClipSymmetricDifference
            }
        }
    }

    // A contour of an answer: its curves end to end, and the polygon they replace.
    private struct Loop {
        var curves: [Bezier]
        var polygon: [CGPoint]
        let bounds: CGRect

        init(curves: [Bezier], polygon: [CGPoint]) {
            self.curves = curves
            self.polygon = polygon
            bounds = PathCore.pointBounds(polygon)
        }

        var area: CGFloat {
            polygon.indices.reduce(0) {
                $0 + (polygon[$1] - polygon[0]).cross(polygon[($1 + 1) % polygon.count] - polygon[0])
            } / 2
        }

        // The contour starts at the vertex after the right end of the leftmost
        // run of its lowest vertices (PathDerived "Order of an answer").
        mutating func startAboveLowest() {
            let count = curves.count
            let points = curves.map { Mesh.rounded($0.points[0]) }
            var end = points.indices.min { (points[$0].y, points[$0].x) < (points[$1].y, points[$1].x) }!
            for _ in 0..<count {
                let next = (end + 1) % count, previous = (end + count - 1) % count
                if curves[end].points.count == 2 && points[next].y == points[end].y && points[next].x > points[end].x {
                    end = next
                } else if curves[previous].points.count == 2 && points[previous].y == points[end].y
                            && points[previous].x > points[end].x {
                    end = previous
                } else {
                    break
                }
            }
            let first = (end + 1) % count
            curves = Array(curves[first...] + curves[..<first])
        }

        // Where a contour comes among an answer's: higher tops first, level ones
        // in the order of the input segment they lie on, then from the left.
        func rank(in mesh: Mesh) -> (Int64, Int, Int64) {
            let points = curves.map { Mesh.rounded($0.points[0]) }
            let top = points.map(\.y).max()!
            let left = points.indices.filter { points[$0].y == top }.min { points[$0].x < points[$1].x }!
            var at = curves[left].points[0]
            let count = curves.count
            for next in [(left + 1) % count, (left + count - 1) % count] where points[next].y == top {
                at = (at + curves[next].points[0]) * 0.5
                break
            }
            let segment = mesh.chords.firstIndex { $0.nearest(at).distance <= PathSets.slack }
            return (-top, segment ?? mesh.chords.count, points[left].x)
        }

        // The winding number about a point, or nil for a point on the polygon.
        func winding(at point: CGPoint) -> Int? {
            var result = 0
            for (index, a) in polygon.enumerated() {
                let b = polygon[(index + 1) % polygon.count]
                let side = (b - a).cross(point - a)
                if side == 0 && point.x >= min(a.x, b.x) && point.x <= max(a.x, b.x)
                    && point.y >= min(a.y, b.y) && point.y <= max(a.y, b.y) { return nil }
                if a.y <= point.y && point.y < b.y && side > 0 { result += 1 }
                if b.y <= point.y && point.y < a.y && side < 0 { result -= 1 }
            }
            return result
        }

        // Whether this contour lies around another that neither crosses nor repeats it.
        func surrounds(_ other: Loop) -> Bool {
            guard bounds.minX <= other.bounds.minX && bounds.maxX >= other.bounds.maxX
                    && bounds.minY <= other.bounds.minY && bounds.maxY >= other.bounds.maxY else { return false }
            for (index, a) in other.polygon.enumerated() {
                let b = other.polygon[(index + 1) % other.polygon.count]
                if let winding = winding(at: (a + b) * 0.5) { return winding != 0 }
            }
            return false
        }
    }

    private let exponent: Int
    private let tolerance: CGFloat

    // One grid unit is 2^-48 after scaling.
    private static let grid: CGFloat = 0x1p48
    // How far a vertex may lie from a chord it is on, after rounding.
    private static let slack: CGFloat = 0x1p-44

    init(_ paths: CGPath...) {
        let points = paths.flatMap { $0.core.finiteContours.elements.flatMap(\.pointList) }
        let largest = points.reduce(CGFloat(0)) { max($0, abs($1.x), abs($1.y)) }
        let exponent = largest > 0 ? Int(largest.exponent) : 0
        self.exponent = exponent
        let bounds = PathCore.pointBounds(points.map { Self.scaled($0, by: -exponent) })
        let size = bounds.isNull ? 0 : max(bounds.width, bounds.height)
        tolerance = max(size / 1_000_000, 0x1p-40)
    }

    private static func scaled(_ point: CGPoint, by exponent: Int) -> CGPoint {
        CGPoint(x: CGFloat(scalbn(Double(point.x), Int32(exponent))),
                y: CGFloat(scalbn(Double(point.y), Int32(exponent))))
    }

    // The scaled segments of each subpath, without those that are a single point.
    private func contours(of core: PathCore, closingAll: Bool) -> [(curves: [Bezier], closed: Bool)] {
        core.finiteContours.subpaths(retracing: true).compactMap { subpath in
            var curves = subpath.curves
            if (closingAll || subpath.closed) && subpath.end != subpath.start {
                curves.append(Bezier(points: [subpath.end, subpath.start]))
            }
            curves = curves.map { curve in Bezier(points: curve.points.map { Self.scaled($0, by: -exponent) }) }
            curves.removeAll { curve in curve.points.allSatisfy { $0 == curve.points[0] } }
            return curves.isEmpty ? nil : (curves, subpath.closed)
        }
    }

    // MARK: - The polygons and their tags

    // The longest second difference of a curve's control points, zero for a line.
    private static func bend(_ curve: Bezier) -> CGFloat {
        let p = curve.points
        return (0..<max(0, p.count - 2)).reduce(0) { max($0, (p[$1] - p[$1 + 1] * 2 + p[$1 + 2]).magnitude) }
    }

    // The chords of a curve in the area operations: a power of two, at least 16,
    // that keeps them within a quarter of a path unit of the curve (PathDerived,
    // "Observed by the fuzzer").
    private func areaChords(_ curve: Bezier) -> Int {
        let degree = CGFloat(curve.points.count - 1)
        if degree < 2 { return 1 }
        let need = degree * (degree - 1) / 8 * Self.bend(curve) / CGFloat(scalbn(0.25, Int32(-exponent)))
        var count = 16
        while count < 4096 && CGFloat(count * count) < need { count *= 2 }
        return count
    }

    // The line operations cut finer, within a millionth of the operands' size.
    private func lineChords(_ curve: Bezier) -> Int {
        min(4096, max(1, Int((0.75 * Self.bend(curve) / tolerance).squareRoot().rounded(.up))))
    }

    private struct Chord {
        var curve: Int
        var index: Int
        var count: Int
        var start: CGPoint
        var end: CGPoint

        // The parameter on the chord nearest a point, and the point's distance.
        func nearest(_ point: CGPoint) -> (at: CGFloat, distance: CGFloat) {
            let d = end - start, p = point - start
            let square = d.x * d.x + d.y * d.y
            let s = square > 0 ? min(1, max(0, (p.x * d.x + p.y * d.y) / square)) : 0
            return (s, (p - d * s).magnitude)
        }

        func parameter(at s: CGFloat) -> CGFloat { (CGFloat(index) + s) / CGFloat(count) }
    }

    private struct Key: Hashable {
        var x: Int64
        var y: Int64
    }

    private final class Mesh {
        var curves: [Bezier] = []
        var chords: [Chord] = []
        // The chords through the vertex of tag i + 1, and through each input point.
        var vertices: [[Int]] = []
        var places: [Key: [Int]] = [:]

        // Flattens a contour into a polygon, or into an open line.
        func add(_ contour: [Bezier], closed: Bool, chords cut: (Bezier) -> Int) -> [NashiClipPoint] {
            var ends: [CGPoint] = []
            let first = chords.count
            for curve in contour {
                let p = curve.points, count = cut(curve)
                var start = p[0]
                for i in 0..<count {
                    let end = i + 1 == count ? p.last! : curve.value(at: CGFloat(i + 1) / CGFloat(count))
                    chords.append(Chord(curve: curves.count, index: i, count: count, start: start, end: end))
                    ends.append(start)
                    start = end
                }
                curves.append(curve)
            }
            if !closed { ends.append(contour.last!.points.last!) }
            let count = chords.count - first
            return ends.indices.map { i in
                var incident: [Int] = []
                if i > 0 { incident.append(first + i - 1) }
                if i < count { incident.append(first + i) }
                if closed && i == 0 { incident.append(chords.count - 1) }
                vertices.append(incident)
                let point = Self.rounded(ends[i])
                places[Key(x: point.x, y: point.y), default: []] += incident
                return NashiClipPoint(x: point.x, y: point.y, tag: Int64(vertices.count))
            }
        }

        static func rounded(_ point: CGPoint) -> (x: Int64, y: Int64) {
            (Int64((point.x * PathSets.grid).rounded()), Int64((point.y * PathSets.grid).rounded()))
        }

        func incident(_ point: NashiClipPoint) -> [Int] {
            point.tag > 0 ? vertices[Int(point.tag - 1)] : []
        }

        // The tag of the vertex where two edges meet.
        func tag(_ a: NashiClipPoint, _ b: NashiClipPoint, _ c: NashiClipPoint, _ d: NashiClipPoint,
                 _ at: NashiClipPoint) -> Int64 {
            var through = incident(at)
            for (from, to) in [(a, b), (c, d)] {
                let other = incident(to)
                if let chord = incident(from).first(where: other.contains) { through.append(chord) }
            }
            vertices.append(through)
            return Int64(vertices.count)
        }

        func candidates(_ point: NashiClipPoint) -> [Int] {
            incident(point) + (places[Key(x: point.x, y: point.y)] ?? [])
        }

        static func point(_ point: NashiClipPoint) -> CGPoint {
            CGPoint(x: CGFloat(point.x) / PathSets.grid, y: CGFloat(point.y) / PathSets.grid)
        }

        // The chords an edge lies on, with the parameters of its ends.
        func lying(_ u: NashiClipPoint, _ v: NashiClipPoint) -> [(chord: Int, from: CGFloat, to: CGFloat)] {
            var seen: Set<Int> = []
            return (candidates(u) + candidates(v)).compactMap { number in
                guard seen.insert(number).inserted else { return nil }
                let from = chords[number].nearest(Self.point(u)), to = chords[number].nearest(Self.point(v))
                guard from.distance <= PathSets.slack, to.distance <= PathSets.slack else { return nil }
                return (number, from.at, to.at)
            }
        }
    }

    private func clip(_ operation: NashiClipOperation, rule: CGPathFillRule, mesh: Mesh,
                      subjects: [[NashiClipPoint]], lines: [[NashiClipPoint]], clips: [[NashiClipPoint]])
        -> (closed: [[NashiClipPoint]], open: [[NashiClipPoint]]) {
        func pass<R>(_ paths: [[NashiClipPoint]], _ body: (NashiClipPaths) -> R) -> R {
            let points = paths.flatMap { $0 }, lengths = paths.map(\.count)
            return points.withUnsafeBufferPointer { points in
                lengths.withUnsafeBufferPointer { lengths in
                    body(NashiClipPaths(points: points.baseAddress, lengths: lengths.baseAddress, count: lengths.count))
                }
            }
        }
        var closed = NashiClipPaths(), open = NashiClipPaths()
        defer {
            nashi_clip_free(&closed)
            nashi_clip_free(&open)
        }
        let status = pass(subjects) { subjects in
            pass(lines) { lines in
                pass(clips) { clips in
                    nashi_clip(operation, rule == .evenOdd ? NashiClipEvenOdd : NashiClipNonZero, false,
                               subjects, lines, clips, { context, a, b, c, d, at in
                                   Unmanaged<Mesh>.fromOpaque(context!).takeUnretainedValue().tag(a, b, c, d, at)
                               }, Unmanaged.passUnretained(mesh).toOpaque(), &closed, &open)
                }
            }
        }
        // Coordinates are in range by scaling, which leaves an exhausted memory
        // or a failure inside the engine.
        precondition(status == NashiClipDone, "Clipper2 failed on a path")
        func read(_ paths: NashiClipPaths) -> [[NashiClipPoint]] {
            var next = 0
            return (0..<paths.count).map { i in
                let length = paths.lengths![i]
                defer { next += length }
                return Array(UnsafeBufferPointer(start: paths.points! + next, count: length))
            }
        }
        return (read(closed), read(open))
    }

    // MARK: - Restoring curves

    private static func derivative(_ curve: Bezier, at t: CGFloat) -> CGPoint {
        let degree = CGFloat(curve.points.count - 1)
        return Bezier(points: zip(curve.points.dropFirst(), curve.points).map { ($0 - $1) * degree }).value(at: t)
    }

    // The parameters where two curves meet, by Newton's method from a vertex
    // near their crossing; nil if it does not settle close to that vertex.
    private func meeting(_ a: Bezier, _ s: CGFloat, _ b: Bezier, _ t: CGFloat,
                         near vertex: CGPoint) -> (CGFloat, CGFloat)? {
        var s = s, t = t
        for _ in 0..<20 {
            let gap = a.value(at: s) - b.value(at: t)
            let da = Self.derivative(a, at: s), db = Self.derivative(b, at: t)
            let determinant = db.cross(da)
            if abs(determinant) <= 1e-9 * da.magnitude * db.magnitude { break }
            let ds = gap.cross(db) / determinant, dt = gap.cross(da) / determinant
            s = min(1, max(0, s + ds))
            t = min(1, max(0, t + dt))
            if abs(ds) < 1e-15 && abs(dt) < 1e-15 { break }
        }
        let p = a.value(at: s)
        guard (p - b.value(at: t)).magnitude <= Self.slack, (p - vertex).magnitude <= 4 * tolerance else { return nil }
        return (s, t)
    }

    // A parameter that rounding alone keeps from an end of its curve is that end.
    private static func snapped(_ t: CGFloat, on curve: Bezier) -> CGFloat {
        if t < 0.5 && isPoint(curve, from: 0, to: t) { return 0 }
        if t > 0.5 && isPoint(curve, from: t, to: 1) { return 1 }
        return t
    }

    // Whether a part of a curve is no more than a point. Its ends alone do not
    // tell: a part that leaves a point can come back to it.
    private static func isPoint(_ curve: Bezier, from: CGFloat, to: CGFloat) -> Bool {
        let points = part(curve, from: from, to: to)
        return points.allSatisfy { ($0 - points[0]).magnitude <= slack }
    }

    private static func part(_ curve: Bezier, from: CGFloat, to: CGFloat) -> [CGPoint] {
        if from > to { return part(curve, from: to, to: from).reversed() }
        // A line keeps a coordinate its ends share.
        if curve.points.count == 2 {
            let a = curve.points[0], d = curve.points[1] - a
            return [from == 0 ? a : a + d * from, to == 1 ? curve.points[1] : a + d * to]
        }
        if to == 0 { return Array(repeating: curve.points[0], count: curve.points.count) }
        let head = to < 1 ? curve.split(at: to).0 : curve
        return (from > 0 ? head.split(at: from / to).1 : head).points
    }

    // Edges on one curve in one direction, between two vertices.
    private struct Run {
        var curve: Int?
        var from: CGFloat
        var to: CGFloat
        var count: Int
        var start: CGPoint

        func continued(by next: Run) -> Bool {
            curve != nil && curve == next.curve && (to - from) * (next.to - next.from) > 0
                && abs(next.from - to) <= 0.5 / CGFloat(count)
        }
    }

    // Where two contours meet at a crossing of the input, they are one if one
    // region lies above the point and the other below it, and two otherwise.
    // Where the input turns, or a horizontal ray meets a slanted one, Clipper2's
    // choice stays.
    private static func joined(_ rings: [[NashiClipPoint]], joints: Joints) -> [[NashiClipPoint]] {
        let points = rings.flatMap { $0 }
        var previous: [Int] = [], following: [Int] = []
        for ring in rings {
            let first = previous.count
            for i in ring.indices {
                previous.append(first + (i + ring.count - 1) % ring.count)
                following.append(first + (i + 1) % ring.count)
            }
        }
        var passages: [Key: [Int]] = [:]
        for (i, point) in points.enumerated() { passages[Key(x: point.x, y: point.y), default: []].append(i) }

        var next = following
        for (at, pair) in passages where pair.count == 2 && !joints.corners.contains(at) {
            func ray(_ i: Int) -> (x: Double, y: Double) {
                var x = Double(points[i].x - at.x), y = Double(points[i].y - at.y)
                // Along a curve through its joint, the tangent and not the chord.
                if let tangent = joints.tangents[at] {
                    let tx = Double(tangent.x), ty = Double(tangent.y)
                    let along = x * tx + y * ty
                    if abs(x * ty - y * tx) < 0.1 * abs(along) { (x, y) = along > 0 ? (tx, ty) : (-tx, -ty) }
                }
                return (x, y)
            }
            let rays = (pair.map { following[$0] } + pair.map { previous[$0] }).map(ray)
            if rays.contains(where: { $0.y == 0 }) && rays.contains(where: { $0.x != 0 && $0.y != 0 }) { continue }
            let ends = rays.map { (angle: atan2($0.y, $0.x), above: $0.y > 0 || $0.y == 0 && $0.x < 0) }
            let out = Array(ends[..<2]), into = Array(ends[2...])
            guard Set((out + into).map(\.angle)).count == 4 else { continue }
            // The incoming ray that closes the region counterclockwise of an outgoing one.
            func closing(_ i: Int) -> Int? {
                func turn(_ angle: Double) -> Double {
                    angle > out[i].angle ? angle - out[i].angle : angle - out[i].angle + 2 * .pi
                }
                let first = (out + into).map(\.angle).filter { $0 != out[i].angle }.min { turn($0) < turn($1) }
                return into.firstIndex { $0.angle == first }
            }
            guard let a = closing(0), let b = closing(1), a != b else { continue }
            let joins = out[0].above == into[a].above && out[1].above == into[b].above
                && out[0].above != out[1].above
            // Each passage keeps its own region unless the two are joined.
            if (a == 0) == joins { next.swapAt(pair[0], pair[1]) }
        }

        var seen = Array(repeating: false, count: points.count)
        var result: [[NashiClipPoint]] = []
        for start in points.indices where !seen[start] {
            var ring: [NashiClipPoint] = []
            var i = start
            while !seen[i] {
                seen[i] = true
                ring.append(points[i])
                i = next[i]
            }
            result.append(ring)
        }
        return result
    }

    // The points where the elements of the input meet: those where a contour
    // changes direction, and the direction of a curve that goes on through one.
    private struct Joints {
        var corners: Set<Key> = []
        var tangents: [Key: CGPoint] = [:]
    }

    private static func joints(_ contours: [[Bezier]]) -> Joints {
        var result = Joints()
        for contour in contours {
            for (i, curve) in contour.enumerated() {
                let before = contour[(i + contour.count - 1) % contour.count]
                let start = curve.points[0], end = before.points.last!
                let arriving = end - before.points.last { $0 != end }!
                let leaving = curve.points.first { $0 != start }! - start
                let point = Mesh.rounded(start)
                let key = Key(x: point.x, y: point.y)
                if abs(arriving.cross(leaving)) > 1e-9 * arriving.magnitude * leaving.magnitude
                    || arriving.x * leaving.x + arriving.y * leaving.y < 0 {
                    result.corners.insert(key)
                } else if before.points.count > 2 || curve.points.count > 2 {
                    result.tangents[key] = leaving
                }
            }
        }
        return result
    }

    private func restored(_ ring: [NashiClipPoint], mesh: Mesh) -> Loop? {
        var runs: [Run] = []
        for (index, u) in ring.enumerated() {
            let v = ring[(index + 1) % ring.count]
            let found = mesh.lying(u, v)
            let match = found.first { mesh.chords[$0.chord].curve == runs.last?.curve } ?? found.first
            var run = Run(curve: nil, from: 0, to: 0, count: 1, start: Mesh.point(u))
            if let match {
                let chord = mesh.chords[match.chord]
                run = Run(curve: chord.curve, from: chord.parameter(at: match.from),
                          to: chord.parameter(at: match.to), count: chord.count, start: run.start)
            }
            if runs.last?.continued(by: run) == true { runs[runs.count - 1].to = run.to }
            else { runs.append(run) }
        }
        if runs.count > 1 && runs.last!.continued(by: runs[0]) {
            let last = runs.removeLast()
            runs[0].from = last.from
            runs[0].start = last.start
        }

        // Where one run ends and the next begins.
        var joints = runs.map(\.start)
        for i in runs.indices {
            let previous = (i + runs.count - 1) % runs.count
            var a = runs[previous], b = runs[i]
            if let first = a.curve { a.to = Self.snapped(a.to, on: mesh.curves[first]) }
            if let second = b.curve { b.from = Self.snapped(b.from, on: mesh.curves[second]) }
            if let first = a.curve, let second = b.curve {
                let crossing = [mesh.curves[first], mesh.curves[second]]
                // Two lines meet exactly; a curve meets where its chord does.
                if crossing.allSatisfy({ $0.points.count == 2 }),
                   let (s, t) = meeting(crossing[0], a.to, crossing[1], b.from, near: b.start) {
                    a.to = Self.snapped(s, on: crossing[0])
                    b.from = Self.snapped(t, on: crossing[1])
                    joints[i] = crossing[1].value(at: b.from)
                }
                // A crossing with a line along an axis lies on that axis exactly.
                for line in crossing where line.points.count == 2 {
                    if line.points[0].x == line.points[1].x { joints[i].x = line.points[0].x }
                    if line.points[0].y == line.points[1].y { joints[i].y = line.points[0].y }
                }
            }
            if let second = b.curve, b.from == 0 || b.from == 1 {
                joints[i] = mesh.curves[second].points[b.from == 0 ? 0 : mesh.curves[second].points.count - 1]
            }
            if let first = a.curve, a.to == 0 || a.to == 1 {
                joints[i] = mesh.curves[first].points[a.to == 0 ? 0 : mesh.curves[first].points.count - 1]
            }
            runs[previous].to = a.to
            runs[i].from = b.from
        }

        var curves: [Bezier] = []
        for (i, run) in runs.enumerated() {
            let start = joints[i], end = joints[(i + 1) % runs.count]
            var points = [start, end]
            if let number = run.curve, mesh.curves[number].points.count > 2 {
                points = Self.part(mesh.curves[number], from: run.from, to: run.to)
                // The part keeps its inner control points; only its ends move to the joints.
                points[0] = start
                points[points.count - 1] = end
            }
            if points.allSatisfy({ ($0 - start).magnitude <= Self.slack }) { continue }
            curves.append(Bezier(points: points))
        }
        Self.mergeStraight(&curves)
        if curves.isEmpty || curves.count < 3 && curves.allSatisfy({ $0.points.count == 2 }) { return nil }
        return Loop(curves: curves, polygon: ring.map(Mesh.point))
    }

    // Lines that go straight on are one line.
    private static func mergeStraight(_ curves: inout [Bezier]) {
        var i = 0
        while curves.count > 2 && i < curves.count {
            let a = curves[i], j = (i + 1) % curves.count, b = curves[j]
            let u = a.points.last! - a.points[0], v = b.points.last! - b.points[0]
            if a.points.count == 2 && b.points.count == 2 && abs(u.cross(v)) <= slack * (u + v).magnitude
                && u.x * v.x + u.y * v.y > 0 {
                curves[i] = Bezier(points: [a.points[0], b.points[1]])
                curves.remove(at: j)
                if j < i { i -= 1 }
            } else {
                i += 1
            }
        }
    }

    private func loops(_ operation: Operation, _ first: [[Bezier]], _ second: [[Bezier]],
                       rule: CGPathFillRule, chords: (Bezier) -> Int) -> [Loop] {
        let mesh = Mesh()
        let subjects = first.map { mesh.add($0, closed: true, chords: chords) }
        let clips = second.map { mesh.add($0, closed: true, chords: chords) }
        let rings = clip(operation.clipper, rule: rule, mesh: mesh,
                         subjects: subjects, lines: [], clips: clips).closed
        let loops = Self.joined(rings, joints: Self.joints(first + second)).compactMap { ring in
            var loop = restored(ring, mesh: mesh)
            loop?.startAboveLowest()
            return loop
        }
        return loops.map { ($0, $0.rank(in: mesh)) }.sorted { $0.1 < $1.1 }.map(\.0)
    }

    // MARK: - Answers

    // Appends a segment in the path's coordinates; a quadratic becomes a cubic (U34, U53).
    private func append(_ curve: Bezier, to core: inout PathCore) {
        let p = curve.points.map { Self.scaled($0, by: exponent) }
        switch p.count {
        case 2: core.elements.append(.line(p[1]))
        case 3:
            core.elements.append(.cubic(control1: p[0] + (p[1] - p[0]) * (2 / 3),
                                        control2: p[2] + (p[1] - p[2]) * (2 / 3), end: p[2]))
        default: core.elements.append(.cubic(control1: p[1], control2: p[2], end: p[3]))
        }
    }

    // The line back to a contour's start is left to the close.
    private func append(closed curves: [Bezier], to core: inout PathCore) {
        core.elements.append(.move(Self.scaled(curves[0].points[0], by: exponent)))
        for (index, curve) in curves.enumerated() where index + 1 < curves.count || curve.points.count > 2 {
            append(curve, to: &core)
        }
        core.elements.append(.close)
    }

    private func path(_ loops: [Loop]) -> PathCore {
        var result = PathCore()
        for loop in loops { append(closed: loop.curves, to: &result) }
        return result
    }

    func combined(_ operation: Operation, _ first: PathCore, _ second: PathCore, rule: CGPathFillRule) -> PathCore {
        path(loops(operation, contours(of: first, closingAll: true).map(\.curves),
                   contours(of: second, closingAll: true).map(\.curves), rule: rule, chords: areaChords))
    }

    // Each outline of the filled region with its holes. Deeper outlines come
    // first, then in the order of the answer (U55–U57).
    func components(of core: PathCore, rule: CGPathFillRule) -> [PathCore] {
        let all = loops(.union, contours(of: core, closingAll: true).map(\.curves), [], rule: rule,
                        chords: areaChords)
        let outlines = all.filter { $0.area > 0 }
        let depths = outlines.indices.map { i in
            outlines.indices.filter { $0 != i && outlines[$0].surrounds(outlines[i]) }.count
        }
        var members = outlines.map { [$0] }
        for hole in all where hole.area < 0 {
            let owner = outlines.indices.filter { outlines[$0].surrounds(hole) }.max { depths[$0] < depths[$1] }
            if let owner { members[owner].append(hole) }
        }
        return outlines.indices.sorted { (depths[$1], $0) < (depths[$0], $1) }
            .map { path(members[$0]) }
    }

    // MARK: - Lines

    // The parts of each segment of a line inside or outside the region of a mask,
    // in the line's own order. A line along the boundary is outside (U48–U53).
    func clippedLines(of line: PathCore, by other: PathCore, keepingInside: Bool,
                      rule: CGPathFillRule) -> PathCore {
        let mask = loops(.union, contours(of: other, closingAll: true).map(\.curves), [], rule: rule,
                         chords: lineChords)
        let receiver = contours(of: line, closingAll: false)
        // Without a region there is nothing to subtract from either (U54).
        if mask.isEmpty || receiver.isEmpty { return PathCore() }
        let inside = self.inside(receiver.map(\.curves), mask: mask)

        var result = PathCore()
        var number = 0
        for contour in receiver {
            var pieces: [[Bezier]] = []
            var whole = true
            // Whether the last piece reaches the end of the segment before.
            var reaching = false
            var startsAtStart = false
            for (index, curve) in contour.curves.enumerated() {
                var kept = inside[number]
                number += 1
                if !keepingInside { kept = Self.complement(kept, of: curve) }
                if kept.count != 1 || kept[0] != (0, 1) { whole = false }
                for (from, to) in kept {
                    let piece = Bezier(points: Self.part(curve, from: from, to: to))
                    if from == 0 && reaching { pieces[pieces.count - 1].append(piece) }
                    else {
                        if index == 0 && from == 0 { startsAtStart = true }
                        pieces.append([piece])
                    }
                    reaching = false
                }
                reaching = kept.last?.1 == 1
            }
            if contour.closed && whole {
                append(closed: pieces[0], to: &result)
                continue
            }
            // A closed subpath that is cut goes on through its start (U49).
            if contour.closed && reaching && startsAtStart && pieces.count > 1 {
                let first = pieces.removeFirst()
                pieces[pieces.count - 1] += first
            }
            for piece in pieces {
                result.elements.append(.move(Self.scaled(piece[0].points[0], by: exponent)))
                for curve in piece { append(curve, to: &result) }
            }
        }
        return result
    }

    private typealias Interval = (CGFloat, CGFloat)

    // For each segment of the line, the parameter intervals inside the mask.
    private func inside(_ line: [[Bezier]], mask: [Loop]) -> [[Interval]] {
        let mesh = Mesh()
        let lines = line.map { mesh.add($0, closed: false, chords: lineChords) }
        let segments = mesh.curves.count, chords = mesh.chords.count
        let clips = mask.map { mesh.add($0.curves, closed: true, chords: lineChords) }
        let open = clip(NashiClipIntersection, rule: .winding, mesh: mesh,
                        subjects: [], lines: lines, clips: clips).open

        var result: [[Interval]] = Array(repeating: [], count: segments)
        for path in open {
            for (u, v) in zip(path, path.dropFirst()) {
                guard let match = mesh.lying(u, v).first(where: { $0.chord < chords }) else { continue }
                let chord = mesh.chords[match.chord]
                let curve = mesh.curves[chord.curve]
                // The end of the edge as a parameter of the segment, made exact where it crosses the mask.
                func parameter(_ point: NashiClipPoint, _ s: CGFloat) -> CGFloat {
                    let t = chord.parameter(at: s)
                    for other in mesh.candidates(point) where other >= chords {
                        let edge = mesh.chords[other]
                        let at = edge.parameter(at: edge.nearest(Mesh.point(point)).at)
                        if let (exact, _) = meeting(curve, t, mesh.curves[edge.curve], at, near: Mesh.point(point)) {
                            return Self.snapped(exact, on: curve)
                        }
                    }
                    return Self.snapped(t, on: curve)
                }
                let from = parameter(u, match.from), to = parameter(v, match.to)
                result[chord.curve].append((min(from, to), max(from, to)))
            }
        }
        let sides = mask.flatMap(\.curves).filter { $0.points.count == 2 }
        return result.indices.map { number in
            let curve = mesh.curves[number]
            // Where a curve turns back, the ends of a chord can coincide, and Clipper2
            // then drops it. A gap whose middle the mask fills is not the mask's.
            var found = result[number].sorted { $0 < $1 }
            var reached: CGFloat = 0
            for next in found + [(1, 1)] {
                if next.0 > reached && Self.fills(mask, curve.value(at: (reached + next.0) / 2)) {
                    found.append((reached, next.0))
                }
                reached = max(reached, next.1)
            }
            var intervals: [Interval] = []
            for interval in found.sorted(by: { $0 < $1 }) {
                if let last = intervals.last,
                   interval.0 <= last.1 || Self.isPoint(curve, from: last.1, to: interval.0) {
                    intervals[intervals.count - 1].1 = max(last.1, interval.1)
                } else {
                    intervals.append(interval)
                }
            }
            if curve.points.count == 2 { Self.remove(sides, from: &intervals, of: curve) }
            return intervals.filter { !Self.isPoint(curve, from: $0.0, to: $0.1) }
        }
    }

    // Whether a point is within the mask's normalized contours, and on none.
    private static func fills(_ mask: [Loop], _ point: CGPoint) -> Bool {
        var winding = 0
        for loop in mask where loop.bounds.contains(point) {
            guard let turns = loop.winding(at: point) else { return false }
            winding += turns
        }
        return winding != 0
    }

    // Takes out of a line segment's intervals what runs along a side of the mask.
    private static func remove(_ sides: [Bezier], from intervals: inout [Interval], of curve: Bezier) {
        let a = curve.points[0], d = curve.points[1] - a
        let square = d.x * d.x + d.y * d.y
        if square == 0 { return }
        for side in sides {
            let p = side.points[0] - a, q = side.points[1] - a
            guard abs(d.cross(p)) <= slack * d.magnitude, abs(d.cross(q)) <= slack * d.magnitude else { continue }
            let s = (p.x * d.x + p.y * d.y) / square, t = (q.x * d.x + q.y * d.y) / square
            let low = snapped(min(1, max(0, min(s, t))), on: curve), high = snapped(min(1, max(0, max(s, t))), on: curve)
            intervals = intervals.flatMap { from, to -> [Interval] in
                [(from, min(to, low)), (max(from, high), to)].filter { $0.0 < $0.1 }
            }
        }
    }

    private static func complement(_ intervals: [Interval], of curve: Bezier) -> [Interval] {
        var result: [Interval] = []
        var from: CGFloat = 0
        for interval in intervals {
            result.append((from, interval.0))
            from = interval.1
        }
        result.append((from, 1))
        return result.filter { $0.0 < $0.1 && !isPoint(curve, from: $0.0, to: $0.1) }
    }
}
