// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_containment_circle_near_boundary(_ r: Recorder) {
    let p = CGPath(ellipseIn: CGRect(x: -100, y: -100, width: 200, height: 200), transform: nil)
    let offsets: [CGFloat] = [-1e-3, -1e-5, -1e-7, 0, 1e-7, 1e-5, 1e-3]
    let radii = offsets.map { 100 + $0 }
    let points = radii.map { radius in
        let coordinate = radius / CGFloat(2).squareRoot()
        return CGPoint(x: coordinate, y: coordinate)
    }
    r.record("radiusBits", radii.map { String(Double($0).bitPattern, radix: 16) })
    r.record("winding", points.map { p.contains($0) })
    r.record("evenOdd", points.map { p.contains($0, using: .evenOdd) })
}
