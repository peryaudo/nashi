// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: alpha_precision
@MainActor
func probe_UIKit_UIView_sunset_mountain_glow(_ r: Recorder) {
    let v = UIView()
    for (i, a) in [0.2, 2.0/3.0].enumerated() {
        v.alpha = CGFloat(a)
        r.record("bits"+String(i), [String(Double(v.alpha).bitPattern), String(v.layer.opacity.bitPattern)])
    }
}
