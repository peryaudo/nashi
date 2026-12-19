// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: alpha_layer_view
@MainActor
func probe_UIKit_UIView_misty_woodland_pond(_ r: Recorder) {
    let v = UIView()
    v.layer.opacity = 0.45
    r.record("view", Double(v.alpha))
    r.record("layer", v.layer.opacity)
}
