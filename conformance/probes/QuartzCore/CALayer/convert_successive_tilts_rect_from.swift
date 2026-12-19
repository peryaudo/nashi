// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_successive_tilts_rect_from(_ r: Recorder) {
    let root = CALayer(), middle = CALayer(), child = CALayer()
    root.bounds = CGRect(x: 12, y: -18, width: 500, height: 400)
    root.position = CGPoint(x: 310, y: 220)
    middle.bounds = CGRect(x: -20, y: 15, width: 180, height: 140)
    middle.position = CGPoint(x: 200, y: 160)
    middle.anchorPoint = CGPoint(x: 0.25, y: 0.65)
    middle.transform = CATransform3DMakeRotation(.pi / 4, 0, 1, 0)
    middle.zPosition = 40
    child.bounds = CGRect(x: 10, y: -5, width: 100, height: 60)
    child.position = CGPoint(x: 75, y: 55)
    child.anchorPoint = CGPoint(x: 0.6, y: 0.25)
    child.transform = CATransform3DMakeRotation(.pi / 6, 1, 0, 0)
    child.zPosition = 30
    var perspective = CATransform3DIdentity
    perspective.m34 = -1.0 / 300
    root.sublayerTransform = perspective
    root.addSublayer(middle)
    middle.addSublayer(child)
    for (index, input) in [CGRect(x: 20, y: 10, width: 60, height: 35), CGRect(x: 50, y: 25, width: 30, height: 20)].enumerated() {
        let first = child.convert(input, from: root)
        let second = root.convert(input, from: child)
        let key = String(index)
        r.record("first-" + key, [Double(first.origin.x), Double(first.origin.y), Double(first.size.width), Double(first.size.height)])
        r.record("second-" + key, [Double(second.origin.x), Double(second.origin.y), Double(second.size.width), Double(second.size.height)])
        let stepFirst = child.convert(middle.convert(input, from: root), from: middle)
        let stepSecond = root.convert(middle.convert(input, from: child), from: middle)
        r.record("stepFirst-" + key, [Double(stepFirst.origin.x), Double(stepFirst.origin.y), Double(stepFirst.size.width), Double(stepFirst.size.height)])
        r.record("stepSecond-" + key, [Double(stepSecond.origin.x), Double(stepSecond.origin.y), Double(stepSecond.size.width), Double(stepSecond.size.height)])
    }
}
