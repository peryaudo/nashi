// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_parent_anchor_z_perspective_rect_from(_ r: Recorder) {
    let root = CALayer(), parent = CALayer(), child = CALayer()
    root.bounds = CGRect(x: 0, y: 0, width: 600, height: 500)
    parent.bounds = CGRect(x: 10, y: 20, width: 300, height: 200)
    parent.position = CGPoint(x: 220, y: 190)
    parent.anchorPoint = CGPoint(x: 0.3, y: 0.7)
    parent.anchorPointZ = 30
    parent.transform = CATransform3DMakeRotation(.pi / 8, 0, 1, 0)
    child.bounds = CGRect(x: 15, y: -25, width: 100, height: 60)
    child.position = CGPoint(x: 130, y: 80)
    child.anchorPoint = CGPoint(x: 0.25, y: 0.75)
    root.addSublayer(parent)
    parent.addSublayer(child)
    var perspective = CATransform3DIdentity
    perspective.m34 = -1.0 / 200
    parent.sublayerTransform = perspective
    for (depthIndex, z) in [CGFloat(0), CGFloat(50), CGFloat(-40)].enumerated() {
        child.zPosition = z
        for (inputIndex, input) in [CGRect(x: 20, y: 5, width: 70, height: 35), CGRect(x: 40, y: 30, width: 20, height: 15)].enumerated() {
            let childResult = child.convert(input, from: root)
            let rootResult = root.convert(input, from: child)
            let key = String(depthIndex) + "-" + String(inputIndex)
            r.record("child-" + key, [Double(childResult.origin.x), Double(childResult.origin.y), Double(childResult.size.width), Double(childResult.size.height)])
            r.record("root-" + key, [Double(rootResult.origin.x), Double(rootResult.origin.y), Double(rootResult.size.width), Double(rootResult.size.height)])
        }
    }
}
