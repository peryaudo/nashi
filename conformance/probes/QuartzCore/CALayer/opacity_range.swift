// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_opacity_range(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 0, y: 0, width: 40, height: 60)
    for (index, value) in ([-0.5, 1.5, 0.1] as [Float]).enumerated() {
        layer.opacity = value
        r.record("stored-"+String(index), layer.opacity)
    }
}
