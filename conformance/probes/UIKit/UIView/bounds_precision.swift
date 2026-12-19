// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_bounds_precision(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    v.bounds = CGRect(x: 0.1, y: 1.0/3.0, width: 40.1, height: 60.0/3.0)
    let a = v.bounds
    r.record("bits", [a.origin.x,a.origin.y,a.size.width,a.size.height].map { String(Double($0).bitPattern) })
}
