// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_set_rotation45(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 80, height: 40)
    layer.position = CGPoint(x: 120, y: 90)
    layer.transform = CATransform3DMakeRotation(.pi / 4, 0, 0, 1)
    layer.frame = CGRect(x: 100, y: 130, width: 120, height: 70)
    r.record("bounds", [Double(layer.bounds.origin.x), Double(layer.bounds.origin.y), Double(layer.bounds.size.width), Double(layer.bounds.size.height)])
    r.record("position", [Double(layer.position.x), Double(layer.position.y)])
    r.record("frame", [Double(layer.frame.origin.x), Double(layer.frame.origin.y), Double(layer.frame.size.width), Double(layer.frame.size.height)])
    r.record("finite", [layer.bounds.width.isFinite, layer.bounds.height.isFinite, layer.position.x.isFinite, layer.position.y.isFinite])
}
