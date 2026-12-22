// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_containment_earlier_open_chord(_ r: Recorder) {
    let p = CGMutablePath()
    p.addLines(between: [CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0), CGPoint(x: 10, y: 10)])
    p.move(to: CGPoint(x: 20, y: 20))
    p.addRect(CGRect(x: 20, y: 20, width: 10, height: 10))
    let points: [CGPoint] = [CGPoint(x: 5, y: 5), CGPoint(x: 8, y: 3), CGPoint(x: 25, y: 25)]
    r.record("winding", points.map { p.contains($0) })
    r.record("evenOdd", points.map { p.contains($0, using: .evenOdd) })
}
