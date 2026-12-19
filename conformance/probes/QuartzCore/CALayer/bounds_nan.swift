// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_bounds_nan(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 5, y: 6, width: .nan, height: 40)
    r.record("stored", layer.bounds)
}
