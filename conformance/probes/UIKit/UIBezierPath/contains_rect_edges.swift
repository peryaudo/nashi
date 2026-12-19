// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_contains_rect_edges(_ r: Recorder) {
    let p = UIBezierPath(rect: CGRect(x: 10, y: 20, width: 30, height: 40))
    r.record("inside", [CGPoint(x: 10, y: 20), CGPoint(x: 40, y: 20), CGPoint(x: 10, y: 60), CGPoint(x: 40, y: 60), CGPoint(x: 25, y: 20), CGPoint(x: 25, y: 60), CGPoint(x: 10, y: 40), CGPoint(x: 40, y: 40)].map { p.contains($0) })
}
