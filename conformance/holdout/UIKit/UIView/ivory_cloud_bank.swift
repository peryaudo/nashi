// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: alpha_view_layer
@MainActor
func probe_UIKit_UIView_ivory_cloud_bank(_ r: Recorder) {
    let v = UIView()
    let child = UIView()
    v.addSubview(child)
    v.alpha = 0.65
    r.record("view", Double(v.alpha))
    r.record("layer", v.layer.opacity)
    r.record("child", Double(child.alpha))
}
