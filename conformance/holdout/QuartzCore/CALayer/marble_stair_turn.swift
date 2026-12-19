// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_marble_stair_turn(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 110, height: 70)
    layer.position = CGPoint(x: 120, y: 90)
    layer.transform = CATransform3DMakeRotation(.pi / 2, 0, 0, 1)
    layer.anchorPoint = CGPoint(x: 0.1, y: 0.6)
    r.record("f", [Double(layer.frame.origin.x), Double(layer.frame.origin.y), Double(layer.frame.size.width), Double(layer.frame.size.height)])
}
