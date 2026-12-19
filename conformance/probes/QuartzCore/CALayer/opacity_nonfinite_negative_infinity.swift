// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_opacity_nonfinite_negative_infinity(_ r: Recorder) {
    let layer = CALayer()
    layer.opacity = 0.5
    layer.opacity = -.infinity
    r.record("stored", Double(layer.opacity))
}
