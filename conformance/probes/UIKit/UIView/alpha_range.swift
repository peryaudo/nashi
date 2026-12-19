// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_alpha_range(_ r: Recorder) {
    let v = UIView()
    for (i, a) in [-0.5, 0.0, 1.0, 1.5].enumerated() {
        v.alpha = CGFloat(a)
        r.record("values"+String(i), [Double(v.alpha), Double(v.layer.opacity)])
    }
}
