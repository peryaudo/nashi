// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_borderWidth_nonfinite_nan(_ r: Recorder) {
    let layer = CALayer()
    layer.borderWidth = 0.5
    layer.borderWidth = .nan
    r.record("stored", Double(layer.borderWidth))
}
