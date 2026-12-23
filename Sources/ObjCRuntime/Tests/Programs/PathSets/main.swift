// SPDX-License-Identifier: Apache-2.0
// The region of each set operation of CGPath against point samples of its
// operands, on seeded paths (docs/spec/CoreGraphics/PathDerived.md, E2).

import CoreGraphics
import Glibc

var checks = 0
func check(_ condition: Bool, _ name: String) {
    checks += 1
    if !condition { print("failed: \(name)") }
}

struct Random {
    var state: UInt64
    mutating func next() -> CGFloat {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return CGFloat(state >> 11) / CGFloat(UInt64(1) << 53)
    }
    mutating func point() -> CGPoint { CGPoint(x: next() * 100, y: next() * 100) }
}

// Two or three contours: polygons that may cross themselves, curves and ellipses.
func path(_ random: inout Random) -> CGMutablePath {
    let result = CGMutablePath()
    for _ in 0..<(2 + Int(random.next() * 2)) {
        let kind = Int(random.next() * 4)
        if kind == 0 {
            let origin = random.point()
            result.addEllipse(in: CGRect(x: origin.x - 25, y: origin.y - 25,
                                         width: 10 + random.next() * 60, height: 10 + random.next() * 60))
            continue
        }
        result.move(to: random.point())
        for _ in 0..<(2 + Int(random.next() * 3)) {
            if kind == 1 { result.addLine(to: random.point()) }
            else if kind == 2 { result.addQuadCurve(to: random.point(), control: random.point()) }
            else { result.addCurve(to: random.point(), control1: random.point(), control2: random.point()) }
        }
        result.closeSubpath()
    }
    return result
}

typealias Segment = (CGPoint, CGPoint)

// The chords of a path, with the line that closes each subpath if asked for.
func segments(_ path: CGPath, closing: Bool) -> [Segment] {
    var result: [Segment] = []
    var start = CGPoint.zero, current = CGPoint.zero
    func close() {
        if closing && current != start { result.append((current, start)) }
    }
    path.flattened(threshold: 0.002).applyWithBlock { pointer in
        let element = pointer.pointee
        switch element.type {
        case .moveToPoint:
            close()
            start = element.points[0]
            current = start
        case .addLineToPoint:
            result.append((current, element.points[0]))
            current = element.points[0]
        default:
            if current != start { result.append((current, start)) }
            current = start
        }
    }
    close()
    return result
}

func distance(_ p: CGPoint, _ segments: [Segment]) -> CGFloat {
    segments.reduce(CGFloat.infinity) { best, segment in
        let (a, b) = segment
        let dx = b.x - a.x, dy = b.y - a.y
        let square = dx * dx + dy * dy
        let s = square > 0 ? min(1, max(0, ((p.x - a.x) * dx + (p.y - a.y) * dy) / square)) : 0
        let x = p.x - a.x - s * dx, y = p.y - a.y - s * dy
        return min(best, (x * x + y * y).squareRoot())
    }
}

let margin: CGFloat = 0.02

// Whether the outlines fill a point, counted here rather than by the framework.
func filled(_ p: CGPoint, _ outlines: [Segment], _ rule: CGPathFillRule) -> Bool {
    var winding = 0
    for (a, b) in outlines where (a.y <= p.y) != (b.y <= p.y) {
        if a.x + (p.y - a.y) / (b.y - a.y) * (b.x - a.x) > p.x { winding += b.y > a.y ? 1 : -1 }
    }
    return rule == .evenOdd ? winding % 2 != 0 : winding != 0
}

func samples(_ random: inout Random, away edges: [Segment]) -> [CGPoint] {
    var result: [CGPoint] = []
    for _ in 0..<150 {
        let p = CGPoint(x: random.next() * 140 - 20, y: random.next() * 140 - 20)
        if distance(p, edges) > margin { result.append(p) }
    }
    return result
}

func compare(_ a: CGPath, _ b: CGPath, _ rule: CGPathFillRule, _ random: inout Random, _ name: String) {
    let first = segments(a, closing: true), second = segments(b, closing: true)
    let points = samples(&random, away: first + second)
    check(points.count > 100, "\(name): enough samples")
    let inA = points.map { filled($0, first, rule) }, inB = points.map { filled($0, second, rule) }
    let answers: [(String, CGPath, (Bool, Bool) -> Bool)] = [
        ("union", a.union(b, using: rule), { $0 || $1 }),
        ("intersection", a.intersection(b, using: rule), { $0 && $1 }),
        ("subtracting", a.subtracting(b, using: rule), { $0 && !$1 }),
        ("symmetricDifference", a.symmetricDifference(b, using: rule), { $0 != $1 }),
        ("normalized", a.normalized(using: rule), { x, _ in x }),
    ]
    for (operation, answer, expected) in answers {
        let outlines = segments(answer, closing: true)
        for fill in [CGPathFillRule.winding, .evenOdd] {
            let wrong = points.indices.filter { filled(points[$0], outlines, fill) != expected(inA[$0], inB[$0]) }
            check(wrong.isEmpty, "\(name) \(operation): \(wrong.count) points differ, first \(wrong.first.map { points[$0] } ?? .zero)")
        }
    }
    check(!points.indices.contains { inA[$0] && inB[$0] } || a.intersects(b, using: rule), "\(name): intersects")

    let parts = a.componentsSeparated(using: rule).map { segments($0, closing: true) }
    let miscounted = points.indices.filter { i in
        parts.filter { filled(points[i], $0, .winding) }.count != (inA[i] ? 1 : 0)
    }
    check(miscounted.isEmpty, "\(name) components: \(miscounted.count) points, first \(miscounted.first.map { points[$0] } ?? .zero)")
}

// Points along a line are in the part cut inside or the part cut outside the mask.
func compareLines(_ line: CGPath, _ mask: CGPath, _ rule: CGPathFillRule, _ name: String) {
    let inside = segments(line.lineIntersection(mask, using: rule), closing: false)
    let outside = segments(line.lineSubtracting(mask, using: rule), closing: false)
    let edges = segments(mask, closing: true)
    var wrong = 0, sampled = 0
    for (a, b) in segments(line, closing: false) {
        let p = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
        if distance(p, edges) <= margin { continue }
        sampled += 1
        let expected = filled(p, edges, rule)
        if (distance(p, inside) < margin) != expected || (distance(p, outside) < margin) == expected { wrong += 1 }
    }
    check(sampled > 0 && wrong == 0, "\(name) lines: \(wrong) of \(sampled) points differ")
}

var random = Random(state: 1)
for number in 0..<12 {
    let a = path(&random), b = path(&random)
    let rule: CGPathFillRule = number % 2 == 0 ? .winding : .evenOdd
    compare(a, b, rule, &random, "seeded \(number)")
    compareLines(a, b, rule, "seeded \(number)")
}

// Curves that nearly touch, or nearly run along one another.
func circle(_ x: CGFloat, _ y: CGFloat) -> CGPath {
    CGPath(ellipseIn: CGRect(x: x, y: y, width: 60, height: 60), transform: nil)
}
let offsets: [CGFloat] = [0, 1e-12, 1e-9, 1e-6, 1e-3]
for (number, offset) in offsets.enumerated() {
    compare(circle(10, 10), circle(70 + offset, 10), .winding, &random, "outside tangent \(number)")
    compare(circle(10, 10), circle(10 + offset, 10), .winding, &random, "almost the same \(number)")
    var turn = CGAffineTransform(translationX: 40, y: 40).rotated(by: offset).translatedBy(x: -40, y: -40)
    compare(circle(10, 10), circle(10, 10).copy(using: &turn)!, .winding, &random, "almost turned \(number)")
}
// The same circle cut into other curves.
var quarter = CGAffineTransform(translationX: 40, y: 40).rotated(by: 0.3).translatedBy(x: -40, y: -40)
compare(circle(10, 10), circle(10, 10).copy(using: &quarter)!, .winding, &random, "cut elsewhere")

// A curve stays a curve: the parts of two circles are cubics.
var kinds: [CGPathElementType] = []
circle(10, 10).union(circle(40, 10)).applyWithBlock { kinds.append($0.pointee.type) }
check(kinds.filter { $0 == .addCurveToPoint }.count >= 4 && !kinds.contains(.addLineToPoint), "curves restored")

// A part of a line that comes back to where it started is kept.
func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGPath {
    CGPath(rect: CGRect(x: x, y: y, width: width, height: height), transform: nil)
}
func keeps(_ result: CGPath, _ expected: CGRect, _ name: String) {
    let box = result.boundingBoxOfPath
    check(!result.isEmpty && abs(box.minX - expected.minX) < 1e-6 && abs(box.minY - expected.minY) < 1e-6
              && abs(box.maxX - expected.maxX) < 1e-6 && abs(box.maxY - expected.maxY) < 1e-6,
          "\(name): box \(box.minX) \(box.minY) \(box.maxX) \(box.maxY)")
}
let loop = CGMutablePath()
loop.move(to: CGPoint(x: 50, y: 50))
loop.addCurve(to: CGPoint(x: 50, y: 50), control1: .zero, control2: CGPoint(x: 100, y: 0))
loop.closeSubpath()
let outAndBack = CGMutablePath()
outAndBack.move(to: CGPoint(x: 10, y: 10))
outAndBack.addQuadCurve(to: CGPoint(x: 10, y: 10), control: CGPoint(x: 90, y: 70))
for (name, line) in [("loop", loop), ("out and back", outAndBack)] {
    let box = line.boundingBoxOfPath
    keeps(line.lineIntersection(rect(-10, -10, 120, 120)), box, "\(name) inside")
    keeps(line.lineSubtracting(rect(200, 200, 10, 10)), box, "\(name) outside")
    check(line.lineSubtracting(rect(-10, -10, 120, 120)).isEmpty, "\(name): nothing outside")
    check(line.lineIntersection(rect(200, 200, 10, 10)).isEmpty, "\(name): nothing inside")
}
// This cubic crosses itself at (50, 300 / 7), on the edge of the mask.
let crossing = CGMutablePath()
crossing.move(to: .zero)
crossing.addCurve(to: CGPoint(x: 100, y: 0), control1: CGPoint(x: 150, y: 100), control2: CGPoint(x: -50, y: 100))
let above = rect(-10, 300 / 7, 120, 100)
let whole = crossing.boundingBoxOfPath
let upper = crossing.lineIntersection(above)
check(!upper.isEmpty && abs(upper.boundingBoxOfPath.minY - 300 / 7) < 1e-6
          && abs(upper.boundingBoxOfPath.maxY - whole.maxY) < 1e-6, "the loop above the crossing")
keeps(crossing.lineSubtracting(above), CGRect(x: 0, y: 0, width: 100, height: 300.0 / 7), "below the crossing")

print("checks: \(checks)")
