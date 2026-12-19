// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_contains_nested_reversed(_ r: Recorder) {
    let p = UIBezierPath(rect: CGRect(x: 10, y: 20, width: 100, height: 80))
    p.append(UIBezierPath(rect: CGRect(x: 30, y: 40, width: 50, height: 30)).reversing())
    p.usesEvenOddFillRule = false
    r.record("inside", [CGPoint(x: 20, y: 30), CGPoint(x: 50, y: 50), CGPoint(x: 120, y: 120)].map { p.contains($0) })
}
