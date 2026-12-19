// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_clipsToBounds_view_layer(_ r: Recorder) {
    let v = UIView()
    let child = UIView()
    v.addSubview(child)
    v.clipsToBounds = true
    r.record("view", v.clipsToBounds)
    r.record("layer", v.layer.masksToBounds)
    r.record("child", child.clipsToBounds)
}
