// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_granite_shelf_weight(_ r: Recorder) {
    let layer = CALayer()
    for (index, v) in [CGFloat(0.2), CGFloat(1.0 / 3.0)].enumerated() {
        layer.zPosition = v
        r.record("bits-"+String(index), [Double(layer.zPosition).bitPattern])
    }
}
