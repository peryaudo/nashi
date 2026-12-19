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
            }
        }
    }
    let op: Name
    let values: [String]

    func operands() -> [CGFloat] {
        guard values.count == op.arity else { refuseGeometry("incorrect operand count for \(op)") }
        return values.map {
            guard let value = Double($0), value.isFinite else { refuseGeometry("expected a finite decimal operand") }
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

private func evaluate(_ operation: GeometryOperation, _ v: [CGFloat]) -> Any {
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
        recorder.record("case " + item.id, item.ops.map {
            ["op": $0.op.rawValue, "value": evaluate($0, $0.operands())] as [String: Any]
        })
    }
}
