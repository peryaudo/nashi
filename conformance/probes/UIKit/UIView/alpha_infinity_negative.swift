// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_alpha_infinity_negative(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    v.alpha = -CGFloat.infinity
    r.record("alpha", Double(v.alpha))
    r.record("opacity", Double(v.layer.opacity))
}
