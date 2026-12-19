// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_orchard_river_walk(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 120, height: 60)
    layer.position = CGPoint(x: 120, y: 90)
    for (index, anchor) in [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 0.25, y: 0.75), CGPoint(x: -1, y: 2)].enumerated() {
        layer.anchorPoint = anchor
        r.record("f-"+String(index), [Double(layer.frame.origin.x), Double(layer.frame.origin.y), Double(layer.frame.size.width), Double(layer.frame.size.height)])
    }
}
