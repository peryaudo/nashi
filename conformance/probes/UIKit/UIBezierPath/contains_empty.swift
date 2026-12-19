// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_contains_empty(_ r: Recorder) {
    let p = UIBezierPath()

    r.record("inside", [CGPoint(x: 30, y: 30), CGPoint(x: 60, y: 60), CGPoint(x: 115, y: 30), CGPoint(x: 110, y: 110)].map { p.contains($0) })
}
