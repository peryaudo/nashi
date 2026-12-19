// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_cornerRadius_nonfinite_negative_infinity(_ r: Recorder) {
    let layer = CALayer()
    layer.cornerRadius = 0.5
    layer.cornerRadius = -.infinity
    r.record("stored", Double(layer.cornerRadius))
}
