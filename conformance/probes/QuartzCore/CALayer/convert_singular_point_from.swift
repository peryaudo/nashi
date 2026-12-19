// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_singular_point_from(_ r: Recorder) {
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
    let input = CGPoint(x: 10, y: 15)
    let result0 = b.convert(input, from: a)
    r.record("finite0", [result0.x.isFinite, result0.y.isFinite])
    r.record("v0", [Double(result0.x), Double(result0.y)])
    let result1 = a.convert(input, from: b)
    r.record("finite1", [result1.x.isFinite, result1.y.isFinite])
    r.record("v1", [Double(result1.x), Double(result1.y)])
}
