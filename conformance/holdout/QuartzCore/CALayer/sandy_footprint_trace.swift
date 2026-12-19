// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_sandy_footprint_trace(_ r: Recorder) {
    let layer = CALayer()
    for (index, v) in [CGFloat(0.2), CGFloat(1.0 / 3.0)].enumerated() {
        let w = 1 - v
        layer.bounds = CGRect(x: v, y: w, width: v, height: w)
        r.record("bits-"+String(index), [Double(layer.bounds.origin.x).bitPattern, Double(layer.bounds.origin.y).bitPattern, Double(layer.bounds.size.width).bitPattern, Double(layer.bounds.size.height).bitPattern])
    }
}
