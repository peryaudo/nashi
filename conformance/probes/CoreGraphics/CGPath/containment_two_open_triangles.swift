// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_containment_two_open_triangles(_ r: Recorder) {
    let p = CGMutablePath()
    p.addLines(between: [CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0), CGPoint(x: 0, y: 10)])
    p.addLines(between: [CGPoint(x: 20, y: 0), CGPoint(x: 30, y: 0), CGPoint(x: 20, y: 10)])
    let points: [CGPoint] = [CGPoint(x: -3, y: 3), CGPoint(x: 3, y: 3), CGPoint(x: 13, y: 3), CGPoint(x: 17, y: 3), CGPoint(x: 23, y: 3), CGPoint(x: 33, y: 3)]
    r.record("winding", points.map { p.contains($0) })
    r.record("evenOdd", points.map { p.contains($0, using: .evenOdd) })
}
