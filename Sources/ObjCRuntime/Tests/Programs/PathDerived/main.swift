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
    case "twice-through-vertex":
        _ = polygon([(0, 0), (50, 50), (100, 100), (100, 0), (50, 50), (0, 100)]).componentsSeparated()
    case "crossing-at-vertex":
        let first = polygon([(0, 0), (50, 50), (100, 100), (100, 0)])
        _ = polygon([(100, 25), (50, 50), (0, 75), (0, 25)], into: first).componentsSeparated()
    default:
        break
    }
    print("returned")
    exit(0)
}

// Contours that only touch at a vertex stay apart (golden components_corner).
let corner = polygon([(0, 0), (100, 0), (100, 100), (0, 100)])
check(polygon([(100, 100), (150, 100), (150, 150), (100, 150)], into: corner).componentsSeparated().count == 2,
      "corner touch")

// Golden pattern_lengths_zero_dash, closer than the probe's relative tolerance.
var points: [CGPoint] = []
line.copy(dashingWithPhase: 0, lengths: [0, 20]).applyWithBlock { points.append($0.pointee.points[0]) }
let expected: [CGFloat] = [0, 0.000015, 20, 20.000015, 40, 40.000015, 60, 60.000015, 80, 80.000015]
check(points.count == expected.count, "five zero dashes")
for (number, pair) in zip(points, expected).enumerated() {
    check(abs(pair.0.x - pair.1) < 0.000001 && pair.0.y == 0, "zero dash point \(number)")
}
print("checks: \(checks)")
