// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_clipsToBounds_layer_view(_ r: Recorder) {
    let v = UIView()
    v.layer.masksToBounds = true
    r.record("view", v.clipsToBounds)
    r.record("layer", v.layer.masksToBounds)
}
