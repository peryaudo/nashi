// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_walnut_ferry_unsealed_wedges(_ r: Recorder) {
    let p = CGMutablePath()
    p.addLines(between: [CGPoint(x: 50, y: 8), CGPoint(x: 38, y: 8), CGPoint(x: 50, y: 24)])
    p.addLines(between: [CGPoint(x: 12, y: 40), CGPoint(x: 12, y: 52), CGPoint(x: 28, y: 40)])
    let points: [CGPoint] = [CGPoint(x: 34, y: 12), CGPoint(x: 46, y: 12), CGPoint(x: 55, y: 12), CGPoint(x: 7, y: 44), CGPoint(x: 16, y: 44), CGPoint(x: 33, y: 44)]
    r.record("winding", points.map { p.contains($0) })
    r.record("evenOdd", points.map { p.contains($0, using: .evenOdd) })
}
