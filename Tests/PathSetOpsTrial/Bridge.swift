// SPDX-License-Identifier: Apache-2.0
// Trial only (docs/spec/CoreGraphics/path-sets-trial.md): these extensions shadow the
// unimplemented CGPath members, so that the public probes compile unmodified against them.
import CoreGraphics
import Foundation

enum Op: Int32 { case union, intersection, subtracting, symmetricDifference, normalized, lineIntersection, lineSubtracting }

struct Element: Codable {
    var verb: Int  // 0 move, 1 line, 2 quadratic, 3 cubic, 4 close
    var points: [CGPoint]
}

func elements(of path: CGPath) -> [Element] {
    var result: [Element] = []
    path.applyWithBlock { pointer in
        let e = pointer.pointee
        let verb = Int(e.type.rawValue)
        let count = [1, 1, 2, 3, 0][verb]
        result.append(Element(verb: verb, points: (0..<count).map { e.points[$0] }))
    }
    return result
}

struct Call: Codable {
    var op: Int
    var evenOdd: Bool
    var a: [Element], b: [Element], result: [Element]
}

// Each closed contour run the other way, from the end of its last segment before the close.
private func contoursReversed(_ path: [Element]) -> [Element] {
    var result: [Element] = [], contour: [Element] = []
    for e in path {
        if e.verb == 0 {
            result += contour
            contour = [e]
        } else if e.verb == 4, contour.count > 1 {
            var ends = contour.map { $0.points.last! }
            result.append(Element(verb: 0, points: [ends.removeLast()]))
            for segment in contour.dropFirst().reversed() {
                result.append(Element(verb: segment.verb, points: Array(segment.points.dropLast().reversed()) + [ends.removeLast()]))
            }
            result.append(e)
            contour = []
        } else {
            contour.append(e)
        }
    }
    return result + contour
}

private func run(_ op: Op, _ a: CGPath, _ b: CGPath?, _ rule: CGPathFillRule) -> CGPath {
    let first = elements(of: a), second = b.map { elements(of: $0) } ?? []
    let evenOdd = rule == .evenOdd
    // Ends the process with status 3 (no such operation) or 4 (the operation failed).
    var output = backend(op, first, second, evenOdd)
    if getenv("TRIAL_REVERSE") != nil { output = contoursReversed(output) }
    let path = CGMutablePath()
    for e in output {
        switch e.verb {
        case 0: path.move(to: e.points[0])
        case 1: path.addLine(to: e.points[0])
        case 2: path.addQuadCurve(to: e.points[1], control: e.points[0])
        case 3: path.addCurve(to: e.points[2], control1: e.points[0], control2: e.points[1])
        default: path.closeSubpath()
        }
    }
    let call = Call(op: Int(op.rawValue), evenOdd: evenOdd, a: first, b: second, result: output)
    let encoder = JSONEncoder()
    encoder.nonConformingFloatEncodingStrategy = .convertToString(positiveInfinity: "inf", negativeInfinity: "-inf", nan: "nan")
    fputs("CALL " + String(decoding: try! encoder.encode(call), as: UTF8.self) + "\n", stderr)
    return path.copy()!
}

extension CGPath {
    func union(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath { run(.union, self, other, rule) }
    func intersection(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath { run(.intersection, self, other, rule) }
    func subtracting(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath { run(.subtracting, self, other, rule) }
    func symmetricDifference(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath { run(.symmetricDifference, self, other, rule) }
    func normalized(using rule: CGPathFillRule = .winding) -> CGPath { run(.normalized, self, nil, rule) }
    func lineIntersection(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath { run(.lineIntersection, self, other, rule) }
    func lineSubtracting(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath { run(.lineSubtracting, self, other, rule) }
}
