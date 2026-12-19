// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_alpha_view_layer(_ r: Recorder) {
    let v = UIView()
    let child = UIView()
    v.addSubview(child)
    v.alpha = 0.35
    r.record("view", Double(v.alpha))
    r.record("layer", v.layer.opacity)
    r.record("child", Double(child.alpha))
}
