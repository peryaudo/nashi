// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_alpha_layer_view(_ r: Recorder) {
    let v = UIView()
    v.layer.opacity = 0.35
    r.record("view", Double(v.alpha))
    r.record("layer", v.layer.opacity)
}
