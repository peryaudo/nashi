// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_contains_mixed(_ r: Recorder) {
    let p = UIBezierPath()
    p.move(to: CGPoint(x: 20, y: 20))
    p.addLine(to: CGPoint(x: 100, y: 20))
    p.addLine(to: CGPoint(x: 20, y: 100))
    p.append(UIBezierPath(rect: CGRect(x: 105, y: 20, width: 20, height: 30)))
    r.record("inside", [CGPoint(x: 30, y: 30), CGPoint(x: 60, y: 60), CGPoint(x: 115, y: 30), CGPoint(x: 110, y: 110)].map { p.contains($0) })
}
