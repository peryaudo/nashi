// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_singular_shear_rect_from(_ r: Recorder) {
    let parent = CALayer(), a = CALayer(), b = CALayer()
    parent.bounds = CGRect(x: 15, y: 25, width: 500, height: 300)
    a.bounds = CGRect(x: -10, y: 20, width: 100, height: 80)
    a.position = CGPoint(x: 90, y: 120)
    a.anchorPoint = CGPoint(x: 0.25, y: 0.75)
    b.bounds = CGRect(x: 30, y: 40, width: 200, height: 60)
    b.position = CGPoint(x: 250, y: 130)
    b.anchorPoint = CGPoint(x: 1, y: 0)
    b.transform = CATransform3DMakeScale(2, 0.5, 1)
    parent.addSublayer(a)
    parent.addSublayer(b)
    var shear = CATransform3DIdentity
    shear.m21 = 0.75
    a.transform = CATransform3DConcat(CATransform3DMakeScale(0, 2, 1), shear)
    for (index, input) in [CGRect(x: 20, y: 10, width: 60, height: 35), CGRect(x: 50, y: 25, width: 30, height: 20)].enumerated() {
        let first = a.convert(input, from: b)
        let second = b.convert(input, from: a)
        let key = String(index)
        r.record("first-" + key, [Double(first.origin.x), Double(first.origin.y), Double(first.size.width), Double(first.size.height)])
        r.record("second-" + key, [Double(second.origin.x), Double(second.origin.y), Double(second.size.width), Double(second.size.height)])
        r.record("firstFinite-" + key, [first.origin.x.isFinite, first.origin.y.isFinite, first.size.width.isFinite, first.size.height.isFinite])
        r.record("secondFinite-" + key, [second.origin.x.isFinite, second.origin.y.isFinite, second.size.width.isFinite, second.size.height.isFinite])
    }
}
