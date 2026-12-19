// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: alpha_range
@MainActor
func probe_UIKit_UIView_silver_cloud_drift(_ r: Recorder) {
    let v = UIView()
    for (i, a) in [-0.25, 0.2, 0.8, 1.25].enumerated() {
        v.alpha = CGFloat(a)
        r.record("values"+String(i), [Double(v.alpha), Double(v.layer.opacity)])
    }
}
