// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_read_depth(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 80, height: 40)
    layer.position = CGPoint(x: 120, y: 90)
    for perspective in [false, true] {
        var t = CATransform3DMakeRotation(.pi / 3, 0, 1, 0)
        if perspective { t.m34 = -1.0 / 200 }
        layer.transform = t
        for (index, depth) in [CGPoint.zero, CGPoint(x: 50, y: 0), CGPoint(x: 0, y: 20)].enumerated() {
            layer.zPosition = depth.x
            layer.anchorPointZ = depth.y
            r.record("f-"+String(perspective)+"-"+String(index), [Double(layer.frame.origin.x), Double(layer.frame.origin.y), Double(layer.frame.size.width), Double(layer.frame.size.height)])
        }
    }
}
