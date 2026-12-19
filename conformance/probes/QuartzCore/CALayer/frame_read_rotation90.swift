// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_read_rotation90(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 80, height: 40)
    layer.position = CGPoint(x: 120, y: 90)
    layer.transform = CATransform3DMakeRotation(.pi / 2, 0, 0, 1)
    r.record("center", [Double(layer.frame.origin.x), Double(layer.frame.origin.y), Double(layer.frame.size.width), Double(layer.frame.size.height)])
    layer.anchorPoint = CGPoint(x: 0.25, y: 0.75)
    r.record("offset", [Double(layer.frame.origin.x), Double(layer.frame.origin.y), Double(layer.frame.size.width), Double(layer.frame.size.height)])
}
