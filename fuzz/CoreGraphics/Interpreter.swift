// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ProbeKit
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

private func refuseGeometry(_ reason: String) -> Never {
    fatalError("NashiFuzz: unusable input: \(reason)")
}

private struct GeometryBatch: Decodable {
    struct Case: Decodable {
        let id: String
        let ops: [GeometryOperation]
    }
    let fuzz: Int
    let module: String
    let cases: [Case]
}

private struct GeometryOperation: Decodable {
    enum Name: String, Decodable {
        case point, size, vector, rect, integerConstruct, rectBounds, rectContains, rectInset, rectOffset
        case rectUnion, rectIntersection, rectDivide, transform, transformConstruct
        case transformConcat, transformInvert, transformRotate, transformScale, transformTranslate
        case transformComponents, transformDecompose, pointApply, sizeApply, rectApply
        case pathMove, pathLine, pathQuad, pathCubic, pathClose, pathRect
        case pathArc, pathRelativeArc, pathTangentArc, pathTransform, pathQuery
        case pathKeep, pathUnion, pathIntersection, pathSubtracting, pathSymmetricDifference
        case pathNormalized, pathIntersects, pathComponents

        var arity: Int {
            switch self {
            case .transformConstruct: return 3
            case .point, .size, .vector, .integerConstruct, .rectBounds: return 4
            case .rectDivide: return 5
            case .rectInset, .rectOffset, .transformInvert, .transformComponents, .transformDecompose: return 6
            case .transformRotate: return 7
            case .rect, .rectUnion, .rectIntersection, .transformScale, .transformTranslate, .pointApply, .sizeApply: return 8
            case .rectContains, .rectApply: return 10
            case .transform, .transformConcat: return 12
            case .pathClose, .pathKeep: return 0
            case .pathUnion, .pathIntersection, .pathSubtracting, .pathSymmetricDifference,
                 .pathNormalized, .pathIntersects, .pathComponents: return 1
            case .pathTransform: return 6
            case .pathMove, .pathLine: return 8
            case .pathQuad, .pathRect: return 10
            case .pathRelativeArc, .pathTangentArc: return 11
            case .pathCubic, .pathArc: return 12
            case .pathQuery: return 12
            }
        }
    }
    let op: Name
    let values: [String]
    // Of a set operation: a segment right after a close starts a subpath of its operands.
    let reopen: Bool?

    // Positions of angles, which bound the number of curves an arc is made of.
    private var angles: [Int] { op == .pathArc || op == .pathRelativeArc ? [3, 4] : [] }

    func operands() -> [CGFloat] {
        guard values.count == op.arity else { refuseGeometry("incorrect operand count for \(op)") }
        return values.enumerated().map { index, text in
            guard let value = Double(text), value.isFinite else { refuseGeometry("expected a finite decimal operand") }
            if op.rawValue.hasPrefix("path"), abs(value) > (angles.contains(index) ? 100 : 1e6) {
                refuseGeometry("path operand out of range")
            }
            if op == .pathArc, index == 5, value != 0, value != 1 { refuseGeometry("expected a direction of 0 or 1") }
            if [.pathUnion, .pathIntersection, .pathSubtracting, .pathSymmetricDifference,
                .pathNormalized, .pathIntersects, .pathComponents].contains(op), value != 0, value != 1 {
                refuseGeometry("expected a fill rule of 0 or 1")
            }
            if op == .integerConstruct, Int(exactly: value) == nil { refuseGeometry("expected an integer operand") }
            return CGFloat(value)
        }
    }
}

// Record tiny nonzero values with their magnitude intact despite ProbeKit's
// six-place decimal rounding. Ordinary numbers use its numeric tolerance.
private func scalar(_ value: CGFloat) -> Any {
    let number = Double(value)
    if number.isFinite && number != 0 && abs(number) < 1e-6 {
        return [number.significand * (number < 0 ? -1 : 1), Double(number.exponent)]
    }
    return number
}

private func point(_ p: CGPoint) -> [Any] { [scalar(p.x), scalar(p.y)] }
private func size(_ s: CGSize) -> [Any] { [scalar(s.width), scalar(s.height)] }
private func vector(_ v: CGVector) -> [Any] { [scalar(v.dx), scalar(v.dy)] }
private func rect(_ r: CGRect) -> [Any] { point(r.origin) + size(r.size) }
private func transform(_ t: CGAffineTransform) -> [Any] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map(scalar)
}

private func roundTrip<T: Codable & Equatable>(_ value: T) -> Bool {
    do {
        return try JSONDecoder().decode(T.self, from: JSONEncoder().encode(value)) == value
    } catch {
        return false
    }
}

private func labels<T>(_ value: T) -> [String] {
    Mirror(reflecting: value).children.map { $0.label ?? "" }
}

private func equality<T: Hashable>(_ a: T, _ b: T) -> [Bool] {
    [a == b, a != b, a != b || a.hashValue == b.hashValue, roundTripHash(a)]
}

private func roundTripHash<T: Hashable>(_ value: T) -> Bool {
    Set([value]).contains(value)
}

// Path coordinates are of ordinary size: what is tiny among them is rounding
// noise, which the comparator's tolerance covers only for a plain number.
private func coordinates(_ p: CGPoint) -> [Any] { [Double(p.x), Double(p.y)] }
private func box(_ r: CGRect) -> [Any] { coordinates(r.origin) + [Double(r.size.width), Double(r.size.height)] }

private typealias Elements = [(type: Int, points: [CGPoint])]

private func elements(of path: CGPath) -> Elements {
    var elements: Elements = []
    path.applyWithBlock { element in
        let type = Int(element.pointee.type.rawValue)
        let count = [1, 1, 2, 3, 0][type]
        elements.append((type, (0..<count).map { element.pointee.points[$0] }))
    }
    return elements
}

// The edges a fill of the path has, open subpaths closed, taken from the
// reported elements. Curves are cut into 64 chords.
private func edges(_ elements: Elements) -> [(CGPoint, CGPoint)] {
    var edges: [(CGPoint, CGPoint)] = []
    var start = CGPoint.zero
    var current = CGPoint.zero
    func curve(_ controls: [CGPoint]) {
        var previous = controls[0]
        for step in 1...64 {
            let t = CGFloat(step) / 64
            var level = controls
            while level.count > 1 {
                level = zip(level, level.dropFirst()).map { a, b in
                    CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
                }
            }
            edges.append((previous, level[0]))
            previous = level[0]
        }
    }
    for element in elements {
        switch element.type {
        case 0:
            edges.append((current, start))
            start = element.points[0]
            current = start
        case 4:
            edges.append((current, start))
            current = start
        case 1:
            edges.append((current, element.points[0]))
            current = element.points[0]
        default:
            curve([current] + element.points)
            current = element.points.last!
        }
    }
    if !elements.isEmpty { edges.append((current, start)) }
    return edges
}

// Containment is compared only away from the edges, one unit or more, which is
// far beyond what flattening a curve moves them. A distance that is not a number
// counts as near.
private func isNear(_ q: CGPoint, _ edges: [(CGPoint, CGPoint)]) -> Bool {
    edges.contains { a, b in
        let dx = Double(b.x - a.x), dy = Double(b.y - a.y)
        let px = Double(q.x - a.x), py = Double(q.y - a.y)
        let squared = dx * dx + dy * dy
        let t = squared == 0 ? 0 : min(1, max(0, (px * dx + py * dy) / squared))
        let distance = ((px - t * dx) * (px - t * dx) + (py - t * dy) * (py - t * dy)).squareRoot()
        return !(distance >= 1)
    }
}

// The fixed grid of the set operations: 64 integer points.
private let grid: [CGPoint] = (0..<8).flatMap { row in
    (0..<8).map { column in CGPoint(x: -87 + 25 * column, y: -87 + 25 * row) }
}

// What a set operation gives that does not depend on the order of vertices: for
// each grid point whether it lies in any of the answer's paths by either rule,
// the tight box of them all, and whether all are empty.
private func region(_ paths: [CGPath], _ operandEdges: [(CGPoint, CGPoint)]) -> [Any] {
    let contained = grid.map { q -> Any in
        guard !isNear(q, operandEdges) else { return "near" }
        return [paths.contains { $0.contains(q, using: .winding) }, paths.contains { $0.contains(q, using: .evenOdd) }]
    }
    let bounds = paths.reduce(CGRect.null) { $0.union($1.boundingBoxOfPath) }
    return [contained, box(bounds), paths.allSatisfy { $0.isEmpty }]
}

// The path with a move before each segment that follows a close without one.
private func reopened(_ path: CGPath) -> CGPath {
    let result = CGMutablePath()
    var start = CGPoint.zero
    var closed = false
    var changed = false
    for (type, points) in elements(of: path) {
        if closed && (1...3).contains(type) {
            result.move(to: start)
            changed = true
        }
        closed = type == 4
        switch type {
        case 0:
            start = points[0]
            result.move(to: start)
        case 1: result.addLine(to: points[0])
        case 2: result.addQuadCurve(to: points[1], control: points[0])
        case 3: result.addCurve(to: points[2], control1: points[0], control2: points[1])
        default: result.closeSubpath()
        }
    }
    // A path without such a segment is handed over as it is.
    return changed ? result : path
}

private func evaluateSet(_ operation: GeometryOperation, _ v: [CGFloat], _ kept: CGPath, _ path: CGPath) -> Any {
    let rule: CGPathFillRule = v[0] == 0 ? .winding : .evenOdd
    let kept = operation.reopen == true ? reopened(kept) : kept
    let path = operation.reopen == true ? reopened(path) : path
    // The edges of an answer lie on the edges of its operands, which both sides report alike.
    let unary = edges(elements(of: path))
    let binary = edges(elements(of: kept)) + unary
    switch operation.op {
    case .pathUnion: return region([kept.union(path, using: rule)], binary)
    case .pathIntersection: return region([kept.intersection(path, using: rule)], binary)
    case .pathSubtracting: return region([kept.subtracting(path, using: rule)], binary)
    case .pathSymmetricDifference: return region([kept.symmetricDifference(path, using: rule)], binary)
    case .pathNormalized: return region([path.normalized(using: rule)], unary)
    case .pathComponents: return region(path.componentsSeparated(using: rule), unary)
    case .pathIntersects: return kept.intersects(path, using: rule)
    default: refuseGeometry("not a set operation")
    }
}

private func evaluatePath(_ operation: GeometryOperation, _ v: [CGFloat], _ path: inout CGMutablePath) -> Any {
    func p(_ i: Int) -> CGPoint { CGPoint(x: v[i], y: v[i + 1]) }
    func t(_ i: Int) -> CGAffineTransform {
        CGAffineTransform(a: v[i], b: v[i + 1], c: v[i + 2], d: v[i + 3], tx: v[i + 4], ty: v[i + 5])
    }
    switch operation.op {
    case .pathMove: path.move(to: p(0), transform: t(2))
    case .pathLine: path.addLine(to: p(0), transform: t(2))
    case .pathQuad: path.addQuadCurve(to: p(2), control: p(0), transform: t(4))
    case .pathCubic: path.addCurve(to: p(4), control1: p(0), control2: p(2), transform: t(6))
    case .pathClose: path.closeSubpath()
    case .pathRect: path.addRect(CGRect(x: v[0], y: v[1], width: v[2], height: v[3]), transform: t(4))
    case .pathArc:
        path.addArc(center: p(0), radius: v[2], startAngle: v[3], endAngle: v[4], clockwise: v[5] != 0, transform: t(6))
    case .pathRelativeArc:
        path.addRelativeArc(center: p(0), radius: v[2], startAngle: v[3], delta: v[4], transform: t(5))
    case .pathTangentArc:
        // The tangent points follow the current point, so that no removal of
        // earlier operations makes the two lines nearly collinear.
        let transform = t(5)
        let current = path.currentPoint.applying(transform.inverted())
        let corner = CGPoint(x: current.x + v[0], y: current.y + v[1])
        let end = CGPoint(x: corner.x + v[2], y: corner.y + v[3])
        path.addArc(tangent1End: corner, tangent2End: end, radius: v[4], transform: transform)
    case .pathTransform:
        var transform = t(0)
        guard let copy = path.mutableCopy(using: &transform) else { return "no copy" }
        path = copy
    case .pathQuery:
        let reported = elements(of: path)
        let outline = edges(reported)
        let contained = stride(from: 0, to: v.count, by: 2).map { i -> Any in
            guard !isNear(p(i), outline) else { return "near" }
            return [path.contains(p(i), using: .winding), path.contains(p(i), using: .evenOdd)]
        }
        return [
            reported.map { [$0.type as Any] + $0.points.flatMap { coordinates($0) } },
            path.isEmpty, coordinates(path.currentPoint), box(path.boundingBox), box(path.boundingBoxOfPath),
            contained,
        ] as [Any]
    default: refuseGeometry("not a path operation")
    }
    return coordinates(path.currentPoint)
}

private func evaluate(_ operation: GeometryOperation, _ v: [CGFloat], _ path: inout CGMutablePath,
                      _ kept: inout CGMutablePath) -> Any {
    func p(_ i: Int) -> CGPoint { CGPoint(x: v[i], y: v[i + 1]) }
    func s(_ i: Int) -> CGSize { CGSize(width: v[i], height: v[i + 1]) }
    func r(_ i: Int) -> CGRect { CGRect(origin: p(i), size: s(i + 2)) }
    func t(_ i: Int) -> CGAffineTransform {
        CGAffineTransform(a: v[i], b: v[i + 1], c: v[i + 2], d: v[i + 3], tx: v[i + 4], ty: v[i + 5])
    }
    switch operation.op {
    case .point:
        var a = CGPoint.zero
        a.x = v[0]; a.y = v[1]
        return [point(a), point(CGPoint()), equality(a, p(2)), a.equalTo(p(2)), roundTrip(a), a.debugDescription, labels(a),
                point(CGPoint(x: Double(v[0]), y: Double(v[1])))] as [Any]
    case .size:
        var a = CGSize.zero
        a.width = v[0]; a.height = v[1]
        return [size(a), size(CGSize()), equality(a, s(2)), a.equalTo(s(2)), roundTrip(a), a.debugDescription, labels(a),
                size(CGSize(width: Double(v[0]), height: Double(v[1])))] as [Any]
    case .vector:
        var a = CGVector.zero
        a.dx = v[0]; a.dy = v[1]
        let b = CGVector(dx: v[2], dy: v[3])
        return [vector(a), vector(CGVector()), equality(a, b), roundTrip(a), a.debugDescription, labels(a),
                vector(CGVector(dx: Double(v[0]), dy: Double(v[1])))] as [Any]
    case .rect:
        var a = CGRect.zero
        a.origin = p(0); a.size = s(2)
        return [rect(a), rect(CGRect()), rect(CGRect.null), rect(CGRect.infinite),
                equality(a, r(4)), a.equalTo(r(4)), roundTrip(a), a.debugDescription, labels(a),
                rect(CGRect(x: Double(v[0]), y: Double(v[1]), width: Double(v[2]), height: Double(v[3]))),
                rect(CGRect(x: v[0], y: v[1], width: v[2], height: v[3]))] as [Any]
    case .integerConstruct:
        let i = v.map { Int($0) }
        return [point(CGPoint(x: i[0], y: i[1])),
                size(CGSize(width: i[0], height: i[1])),
                vector(CGVector(dx: i[0], dy: i[1])),
                rect(CGRect(x: i[0], y: i[1], width: i[2], height: i[3]))]
    case .rectBounds:
        let a = r(0)
        return [[a.minX, a.midX, a.maxX, a.minY, a.midY, a.maxY, a.width, a.height].map(scalar),
                [a.isEmpty, a.isNull, a.isInfinite], rect(a.standardized), rect(a.integral),
                [CGRect.null.isEmpty, CGRect.null.isNull, CGRect.null.isInfinite],
                [CGRect.infinite.isEmpty, CGRect.infinite.isNull, CGRect.infinite.isInfinite]] as [Any]
    case .rectContains:
        return [r(0).contains(r(4)), r(0).contains(p(8))]
    case .rectInset: return rect(r(0).insetBy(dx: v[4], dy: v[5]))
    case .rectOffset: return rect(r(0).offsetBy(dx: v[4], dy: v[5]))
    case .rectUnion: return rect(r(0).union(r(4)))
    case .rectIntersection: return [rect(r(0).intersection(r(4))), r(0).intersects(r(4))] as [Any]
    case .rectDivide:
        let edges: [CGRectEdge] = [.minXEdge, .minYEdge, .maxXEdge, .maxYEdge]
        return edges.map {
            let result = r(0).divided(atDistance: v[4], from: $0)
            return [rect(result.slice), rect(result.remainder)]
        }
    case .transform:
        var a = CGAffineTransform.identity
        a.a = v[0]; a.b = v[1]; a.c = v[2]; a.d = v[3]; a.tx = v[4]; a.ty = v[5]
        return [transform(a), transform(CGAffineTransform()), transform(.identity),
                a.isIdentity, equality(a, t(6)), roundTrip(a),
                transform(CGAffineTransform(v[0], v[1], v[2], v[3], v[4], v[5]))] as [Any]
    case .transformConstruct:
        return [transform(CGAffineTransform(rotationAngle: v[0])),
                transform(CGAffineTransform(scaleX: v[1], y: v[2])),
                transform(CGAffineTransform(translationX: v[1], y: v[2]))]
    case .transformConcat: return transform(t(0).concatenating(t(6)))
    case .transformInvert: return transform(t(0).inverted())
    case .transformRotate: return transform(t(0).rotated(by: v[6]))
    case .transformScale: return transform(t(0).scaledBy(x: v[6], y: v[7]))
    case .transformTranslate: return transform(t(0).translatedBy(x: v[6], y: v[7]))
    case .transformComponents:
        // Geometry's transform memo U2 establishes the unambiguous defaulted initializer.
        var c = CGAffineTransformComponents(scale: s(0), horizontalShear: v[2], rotation: v[3])
        c.translation = CGVector(dx: v[4], dy: v[5])
        return transform(CGAffineTransform(c))
    case .transformDecompose:
        let c = t(0).decomposed()
        return size(c.scale) + [scalar(c.horizontalShear), scalar(c.rotation)] + vector(c.translation)
    case .pointApply: return point(p(0).applying(t(2)))
    case .sizeApply: return size(s(0).applying(t(2)))
    case .rectApply: return rect(r(0).applying(t(4)))
    case .pathMove, .pathLine, .pathQuad, .pathCubic, .pathClose, .pathRect,
         .pathArc, .pathRelativeArc, .pathTangentArc, .pathTransform, .pathQuery:
        return evaluatePath(operation, v, &path)
    case .pathKeep:
        kept = path
        path = CGMutablePath()
        return coordinates(path.currentPoint)
    case .pathUnion, .pathIntersection, .pathSubtracting, .pathSymmetricDifference,
         .pathNormalized, .pathIntersects, .pathComponents:
        return evaluateSet(operation, v, kept, path)
    }
}

func probe_CoreGraphics_Fuzz_Interpreter(_ recorder: Recorder) {
    guard let path = ProcessInfo.processInfo.environment["NASHI_PROBE_INPUT"],
          let attributes = try? FileManager.default.attributesOfItem(atPath: path),
          attributes[.type] as? FileAttributeType == .typeRegular,
          let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
          let batch = try? JSONDecoder().decode(GeometryBatch.self, from: data),
          batch.fuzz == 1, batch.module == "CoreGraphics" else {
        refuseGeometry("expected a CoreGraphics format 1 batch in a regular file")
    }
    var ids = Set<String>()
    for item in batch.cases {
        let bytes = Array(item.id.utf8)
        guard (1...80).contains(bytes.count), bytes[0] != 46, bytes[0] != 45,
              bytes.allSatisfy({ (48...57).contains($0) || (65...90).contains($0) ||
                  (97...122).contains($0) || [45, 46, 95].contains($0) }),
              ids.insert(item.id).inserted else { refuseGeometry("invalid or duplicate case id") }
        for operation in item.ops { _ = operation.operands() }
    }
    recorder.record("fuzz", ["format": 1, "module": "CoreGraphics", "cases": batch.cases.count])
    for item in batch.cases {
        let marker = "NashiFuzz: case \(item.id)\n".utf8CString
        let written = marker.withUnsafeBufferPointer { write(STDERR_FILENO, $0.baseAddress, $0.count - 1) }
        guard written == marker.count - 1 else { refuseGeometry("could not write case marker") }
        var path = CGMutablePath()
        var kept = CGMutablePath()
        recorder.record("case " + item.id, item.ops.map {
            ["op": $0.op.rawValue, "value": evaluate($0, $0.operands(), &path, &kept)] as [String: Any]
        })
    }
}
