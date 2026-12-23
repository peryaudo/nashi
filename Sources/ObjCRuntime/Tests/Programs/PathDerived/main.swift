// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Glibc

var checks = 0
func check(_ condition: Bool, _ name: String) {
    checks += 1
    if !condition { print("failed: \(name)") }
}

let line = CGMutablePath()
line.move(to: .zero)
line.addLine(to: CGPoint(x: 100, y: 0))

func polygon(_ coordinates: [(CGFloat, CGFloat)], into path: CGMutablePath = CGMutablePath()) -> CGMutablePath {
    path.addLines(between: coordinates.map { CGPoint(x: $0.0, y: $0.1) })
    path.closeSubpath()
    return path
}

// Inputs that must end the process; a return is reported by the output.
if CommandLine.arguments.count > 1 {
    switch CommandLine.arguments[1] {
    case "infinite-phase":
        _ = line.copy(dashingWithPhase: .infinity, lengths: [30, 10])
    case "negative-phase-infinite-gap":
        _ = line.copy(dashingWithPhase: -1, lengths: [20, .infinity])
    case "overflowing-segment":
        let long = CGMutablePath()
        long.move(to: CGPoint(x: -1e308, y: 0))
        long.addLine(to: CGPoint(x: 1e308, y: 0))
        _ = long.copy(dashingWithPhase: 0, lengths: [30, 10])
    default:
        break
    }
    print("returned")
    exit(0)
}

// Contours that only touch at a vertex stay apart (PathDerived memo U57).
let corner = polygon([(0, 0), (100, 0), (100, 100), (0, 100)])
check(polygon([(100, 100), (150, 100), (150, 150), (100, 150)], into: corner).componentsSeparated().count == 2,
      "corner touch")

// Crossing edges are told apart from touching ones at any scale that is taken.
let small = polygon([(0, 0), (2e-90, 0), (2e-90, 2e-90), (0, 2e-90)])
check(polygon([(3e-90, 0), (4e-90, 0), (4e-90, 1e-90), (3e-90, 1e-90)], into: small).componentsSeparated().count == 2,
      "small disjoint squares")

// Contours that meet, and ones whose areas would overflow or vanish as they are
// given, are normalized before they are separated (PathDerived memo U57).
check(polygon([(0, 0), (50, 50), (100, 100), (100, 0), (50, 50), (0, 100)]).componentsSeparated().count == 2,
      "twice through a vertex")
let through = polygon([(0, 0), (50, 50), (100, 100), (100, 0)])
// The two run in opposite directions, so where they overlap is not filled.
check(polygon([(100, 25), (50, 50), (0, 75), (0, 25)], into: through).componentsSeparated().count == 2,
      "crossing at a vertex")
let huge = polygon([(-1e308, -1e308), (1e308, -1e308), (1e308, 1e308), (-1e308, 1e308)]).componentsSeparated()
var corners: Set<[CGFloat]> = []
huge.first?.applyWithBlock { pointer in
    if pointer.pointee.type != .closeSubpath {
        corners.insert([pointer.pointee.points[0].x, pointer.pointee.points[0].y])
    }
}
check(huge.count == 1 && corners == [[-1e308, -1e308], [1e308, -1e308], [1e308, 1e308], [-1e308, 1e308]],
      "huge square")
for s: CGFloat in [1e200, 1e-200] {
    let first = polygon([(0, 0), (2 * s, 0), (2 * s, 2 * s), (0, 2 * s)])
    let parts = polygon([(s, s), (3 * s, s), (3 * s, 3 * s), (s, 3 * s)], into: first).componentsSeparated()
    check(parts.count == 1 && abs(parts[0].boundingBoxOfPath.width / s - 3) < 1e-9, "crossing squares of side \(s)")
}
let nan = polygon([(0, 0), (100, 0), (100, 100)])
nan.move(to: CGPoint(x: 200, y: 0))
nan.addQuadCurve(to: CGPoint(x: 300, y: 0), control: CGPoint(x: CGFloat.nan, y: 50))
let finite = nan.componentsSeparated()
check(finite.count == 1 && finite[0].boundingBoxOfPath == CGRect(x: 0, y: 0, width: 100, height: 100),
      "a contour with a NaN is left out")

// Every dash of no length is 2^-16 long (PathDerived memo U22).
var points: [CGPoint] = []
line.copy(dashingWithPhase: 0, lengths: [0, 20]).applyWithBlock { points.append($0.pointee.points[0]) }
let expected: [CGFloat] = [0, 0.000015, 20, 20.000015, 40, 40.000015, 60, 60.000015, 80, 80.000015]
check(points.count == expected.count, "five zero dashes")
for (number, pair) in zip(points, expected).enumerated() {
    check(abs(pair.0.x - pair.1) < 0.000001 && pair.0.y == 0, "zero dash point \(number)")
}
print("checks: \(checks)")
