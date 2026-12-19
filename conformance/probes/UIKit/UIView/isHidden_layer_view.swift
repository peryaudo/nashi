// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_isHidden_layer_view(_ r: Recorder) {
    let v = UIView()
    v.layer.isHidden = true
    r.record("view", v.isHidden)
    r.record("layer", v.layer.isHidden)
}
