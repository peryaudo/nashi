// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_successive_tilts_point_to(_ r: Recorder) {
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
    for (index, input) in [CGPoint(x: 20, y: 10), CGPoint(x: 80, y: 45)].enumerated() {
        let first = child.convert(input, to: root)
        let second = root.convert(input, to: child)
        let key = String(index)
        r.record("first-" + key, [Double(first.x), Double(first.y)])
        r.record("second-" + key, [Double(second.x), Double(second.y)])
        let stepFirst = middle.convert(child.convert(input, to: middle), to: root)
        let stepSecond = middle.convert(root.convert(input, to: middle), to: child)
        r.record("stepFirst-" + key, [Double(stepFirst.x), Double(stepFirst.y)])
        r.record("stepSecond-" + key, [Double(stepSecond.x), Double(stepSecond.y)])
    }
}
