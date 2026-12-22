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

// Golden pattern_lengths_zero_dash, closer than the probe's relative tolerance.
var points: [CGPoint] = []
line.copy(dashingWithPhase: 0, lengths: [0, 20]).applyWithBlock { points.append($0.pointee.points[0]) }
let expected: [CGFloat] = [0, 0.000015, 20, 20.000015, 40, 40.000015, 60, 60.000015, 80, 80.000015]
check(points.count == expected.count, "five zero dashes")
for (number, pair) in zip(points, expected).enumerated() {
    check(abs(pair.0.x - pair.1) < 0.000001 && pair.0.y == 0, "zero dash point \(number)")
}
print("checks: \(checks)")
