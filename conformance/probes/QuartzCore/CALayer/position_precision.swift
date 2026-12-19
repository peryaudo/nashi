// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_position_precision(_ r: Recorder) {
    let layer = CALayer()
    for (index, v) in [CGFloat(0.1), CGFloat(1.0 / 3.0)].enumerated() {
        let w = 1 - v
        layer.position = CGPoint(x: v, y: w)
        r.record("bits-"+String(index), [Double(layer.position.x).bitPattern, Double(layer.position.y).bitPattern])
    }
}
