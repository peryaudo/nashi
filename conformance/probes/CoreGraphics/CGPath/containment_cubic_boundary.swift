// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_containment_cubic_boundary(_ r: Recorder) {
    let forward = CGMutablePath()
    forward.move(to: CGPoint(x: 0, y: 0))
    forward.addCurve(to: CGPoint(x: 100, y: 0), control1: CGPoint(x: 0, y: 100), control2: CGPoint(x: 100, y: 100))
    let reverse = CGMutablePath()
    reverse.move(to: CGPoint(x: 100, y: 0))
    reverse.addCurve(to: CGPoint(x: 0, y: 0), control1: CGPoint(x: 100, y: 100), control2: CGPoint(x: 0, y: 100))

    // The exact cubic values at t = 1/4, 1/2 and 3/4 are representable in binary.
    let points = [
        CGPoint(x: 15.625, y: 56.25),
        CGPoint(x: 50, y: 75),
        CGPoint(x: 84.375, y: 56.25),
    ]
    for (key, path) in [("forward", forward), ("reverse", reverse)] {
        r.record(key + "Winding", points.map { path.contains($0, using: .winding) })
        r.record(key + "EvenOdd", points.map { path.contains($0, using: .evenOdd) })
    }
}
