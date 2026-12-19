// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_cornerRadius_precision(_ r: Recorder) {
    let layer = CALayer()
    for (index, v) in [CGFloat(0.1), CGFloat(1.0 / 3.0)].enumerated() {
        layer.cornerRadius = v
        r.record("bits-"+String(index), [Double(layer.cornerRadius).bitPattern])
    }
}
