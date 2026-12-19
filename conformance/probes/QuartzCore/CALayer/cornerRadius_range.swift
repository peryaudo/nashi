// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_cornerRadius_range(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 0, y: 0, width: 40, height: 60)
    for (index, value) in ([-3, 100, 0.1] as [CGFloat]).enumerated() {
        layer.cornerRadius = value
        r.record("stored-"+String(index), Double(layer.cornerRadius))
    }
}
