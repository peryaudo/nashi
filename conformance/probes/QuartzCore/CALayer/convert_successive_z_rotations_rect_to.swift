// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_successive_z_rotations_rect_to(_ r: Recorder) {
    let root = CALayer(), parent = CALayer(), child = CALayer()
    root.bounds = CGRect(x: 10, y: 20, width: 400, height: 300)
    parent.frame = CGRect(x: 30, y: 50, width: 200, height: 120)
    child.frame = CGRect(x: 15, y: 25, width: 80, height: 60)
    root.addSublayer(parent)
    parent.addSublayer(child)
    parent.transform = CATransform3DMakeRotation(.pi / 6, 0, 0, 1)
    child.transform = CATransform3DMakeRotation(.pi / 4, 0, 0, 1)
    let input = CGRect(x: 5, y: 10, width: 35, height: 20)
    let outwardDirect = child.convert(input, to: root)
    let outwardIntermediate = parent.convert(child.convert(input, to: parent), to: root)
    let inwardDirect = root.convert(input, to: child)
    let inwardIntermediate = parent.convert(root.convert(input, to: parent), to: child)
    for (key, rect) in [("outward-direct", outwardDirect), ("outward-intermediate", outwardIntermediate), ("inward-direct", inwardDirect), ("inward-intermediate", inwardIntermediate)] {
        r.record(key, [Double(rect.origin.x), Double(rect.origin.y), Double(rect.size.width), Double(rect.size.height)])
    }
}
