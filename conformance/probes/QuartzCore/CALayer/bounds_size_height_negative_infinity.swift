// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_bounds_size_height_negative_infinity(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 5, y: 6, width: 40, height: 60)
    layer.position = CGPoint(x: 100, y: 120)
    layer.anchorPoint = CGPoint(x: 0.25, y: 0.75)
    layer.bounds = CGRect(x: 10, y: 20, width: 40, height: -CGFloat.infinity)
    let bounds = layer.bounds
    let position = layer.position
    let frame = layer.frame
    r.record("bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
    r.record("position", [Double(position.x), Double(position.y)])
    r.record("frame", [Double(frame.origin.x), Double(frame.origin.y), Double(frame.size.width), Double(frame.size.height)])
}
