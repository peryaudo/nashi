// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_island_lagoon(_ r: Recorder) {
    let p = UIBezierPath(rect: CGRect(x: 5, y: 10, width: 120, height: 70))
    p.append(UIBezierPath(rect: CGRect(x: 25, y: 25, width: 65, height: 35)))
    p.usesEvenOddFillRule = true
    r.record("inside", [CGPoint(x: 14, y: 16), CGPoint(x: 40, y: 40), CGPoint(x: 135, y: 50)].map { p.contains($0) })
}
