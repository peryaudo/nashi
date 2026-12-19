// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_set_projective_anchor_z(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 100, height: 60)
    layer.position = CGPoint(x: 130, y: 80)
    layer.anchorPoint = CGPoint(x: 0.25, y: 0.75)
    layer.anchorPointZ = 20
    var perspective = CATransform3DIdentity
    perspective.m34 = -1.0 / 200
    layer.transform = CATransform3DConcat(CATransform3DMakeRotation(.pi / 3, 0, 1, 0), perspective)
    layer.frame = CGRect(x: 100, y: 130, width: 120, height: 70)
    let bounds = layer.bounds
    let position = layer.position
    let frame = layer.frame
    r.record("bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
    r.record("position", [Double(position.x), Double(position.y)])
    r.record("frame", [Double(frame.origin.x), Double(frame.origin.y), Double(frame.size.width), Double(frame.size.height)])
}
