// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_isHidden_view_layer(_ r: Recorder) {
    let v = UIView()
    let child = UIView()
    v.addSubview(child)
    v.isHidden = true
    r.record("view", v.isHidden)
    r.record("layer", v.layer.isHidden)
    r.record("child", child.isHidden)
}
