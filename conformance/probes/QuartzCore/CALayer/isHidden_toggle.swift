// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_isHidden_toggle(_ r: Recorder) {
    let layer = CALayer()
    layer.isHidden = true
    r.record("on", layer.isHidden)
    layer.isHidden = false
    r.record("off", layer.isHidden)
}
