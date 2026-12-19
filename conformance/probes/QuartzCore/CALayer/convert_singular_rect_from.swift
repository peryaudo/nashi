// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_singular_rect_from(_ r: Recorder) {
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
    a.transform = CATransform3DMakeScale(0, 2, 1)
    let input = CGRect(x: 10, y: 15, width: 35, height: 20)
    let result0 = b.convert(input, from: a)
    r.record("finite0", [result0.origin.x.isFinite, result0.origin.y.isFinite, result0.size.width.isFinite, result0.size.height.isFinite])
    r.record("v0", [Double(result0.origin.x), Double(result0.origin.y), Double(result0.size.width), Double(result0.size.height)])
    let result1 = a.convert(input, from: b)
    r.record("finite1", [result1.origin.x.isFinite, result1.origin.y.isFinite, result1.size.width.isFinite, result1.size.height.isFinite])
    r.record("v1", [Double(result1.origin.x), Double(result1.origin.y), Double(result1.size.width), Double(result1.size.height)])
}
