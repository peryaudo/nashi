// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_successive_z_rotations_rect_from(_ r: Recorder) {
    let root = CALayer(), parent = CALayer(), child = CALayer()
    root.bounds = CGRect(x: 10, y: 20, width: 400, height: 300)
    parent.frame = CGRect(x: 30, y: 50, width: 200, height: 120)
    child.frame = CGRect(x: 15, y: 25, width: 80, height: 60)
    root.addSublayer(parent)
    parent.addSublayer(child)
    parent.transform = CATransform3DMakeRotation(.pi / 6, 0, 0, 1)
    child.transform = CATransform3DMakeRotation(.pi / 4, 0, 0, 1)
    let input = CGRect(x: 5, y: 10, width: 35, height: 20)
    let outwardDirect = root.convert(input, from: child)
    let outwardIntermediate = root.convert(parent.convert(input, from: child), from: parent)
    let inwardDirect = child.convert(input, from: root)
    let inwardIntermediate = child.convert(parent.convert(input, from: root), from: parent)
    for (key, rect) in [("outward-direct", outwardDirect), ("outward-intermediate", outwardIntermediate), ("inward-direct", inwardDirect), ("inward-intermediate", inwardIntermediate)] {
        r.record(key, [Double(rect.origin.x), Double(rect.origin.y), Double(rect.size.width), Double(rect.size.height)])
    }
}
