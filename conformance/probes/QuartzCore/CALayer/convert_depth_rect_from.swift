// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_depth_rect_from(_ r: Recorder) {
    let root = CALayer(), a = CALayer(), b = CALayer(), c = CALayer()
    root.bounds = CGRect(x: 15, y: 25, width: 500, height: 300)
    root.position = CGPoint(x: 300, y: 250)
    a.bounds = CGRect(x: -10, y: 20, width: 100, height: 80)
    a.position = CGPoint(x: 90, y: 120)
    a.anchorPoint = CGPoint(x: 0.25, y: 0.75)
    b.bounds = CGRect(x: 30, y: 40, width: 200, height: 60)
    b.position = CGPoint(x: 250, y: 130)
    b.anchorPoint = CGPoint(x: 1, y: 0)
    c.frame = CGRect(x: 20, y: 40, width: 50, height: 70)
    root.addSublayer(a)
    root.addSublayer(b)
    a.addSublayer(c)
    var t = CATransform3DMakeRotation(.pi / 3, 0, 1, 0)
    t.m34 = -1.0 / 200
    a.transform = t
    a.zPosition = 50
    a.anchorPointZ = 20
    c.zPosition = 30
    let input = CGRect(x: 10, y: 15, width: 35, height: 20)
    do {
        let converted = a.convert(input, from: b)
        r.record("v0", [Double(converted.origin.x), Double(converted.origin.y), Double(converted.size.width), Double(converted.size.height)])
    }
    do {
        let converted = c.convert(input, from: b)
        r.record("v1", [Double(converted.origin.x), Double(converted.origin.y), Double(converted.size.width), Double(converted.size.height)])
    }
}
