// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_alpha_precision(_ r: Recorder) {
    let v = UIView()
    for (i, a) in [0.1, 1.0/3.0].enumerated() {
        v.alpha = CGFloat(a)
        r.record("bits"+String(i), [String(Double(v.alpha).bitPattern), String(v.layer.opacity.bitPattern)])
    }
}
