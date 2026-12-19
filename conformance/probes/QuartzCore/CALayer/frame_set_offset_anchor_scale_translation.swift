// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_set_offset_anchor_scale_translation(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 80, height: 40)
    layer.position = CGPoint(x: 120, y: 90)
    layer.anchorPoint = CGPoint(x: 0.25, y: 0.75)
    layer.transform = CATransform3DConcat(CATransform3DMakeScale(2, 0.5, 1), CATransform3DMakeTranslation(30, -20, 0))
    layer.frame = CGRect(x: 100, y: 130, width: 120, height: 70)
    let bounds = layer.bounds
    let position = layer.position
    let frame = layer.frame
    r.record("bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
    r.record("position", [Double(position.x), Double(position.y)])
    r.record("frame", [Double(frame.origin.x), Double(frame.origin.y), Double(frame.size.width), Double(frame.size.height)])
}
