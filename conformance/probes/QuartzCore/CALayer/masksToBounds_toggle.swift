// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_masksToBounds_toggle(_ r: Recorder) {
    let layer = CALayer()
    layer.masksToBounds = true
    r.record("on", layer.masksToBounds)
    layer.masksToBounds = false
    r.record("off", layer.masksToBounds)
}
