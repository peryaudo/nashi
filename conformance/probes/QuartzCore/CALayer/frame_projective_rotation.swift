// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_projective_rotation(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.bounds = CGRect(x: 10, y: 20, width: 300, height: 200)
    parent.position = CGPoint(x: 220, y: 190)
    child.bounds = CGRect(x: 15, y: -25, width: 100, height: 60)
    child.position = CGPoint(x: 130, y: 80)
    child.anchorPoint = CGPoint(x: 0.25, y: 0.75)
    parent.addSublayer(child)
    var perspective = CATransform3DIdentity
    perspective.m34 = -1.0 / 200
    child.transform = CATransform3DConcat(CATransform3DMakeRotation(.pi / 3, 0, 1, 0), perspective)
    for (index, z) in [CGFloat(0), CGFloat(50), CGFloat(-40)].enumerated() {
        child.zPosition = z
        let frame = child.frame
        r.record("frame-" + String(index), [Double(frame.origin.x), Double(frame.origin.y), Double(frame.size.width), Double(frame.size.height)])
    }
}
