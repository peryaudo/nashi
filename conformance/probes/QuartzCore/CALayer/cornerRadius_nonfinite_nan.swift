// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_cornerRadius_nonfinite_nan(_ r: Recorder) {
    let layer = CALayer()
    layer.cornerRadius = 0.5
    layer.cornerRadius = .nan
    r.record("stored", Double(layer.cornerRadius))
}
