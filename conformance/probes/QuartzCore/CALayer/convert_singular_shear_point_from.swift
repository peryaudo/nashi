// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_singular_shear_point_from(_ r: Recorder) {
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
    for (index, input) in [CGPoint(x: 20, y: 10), CGPoint(x: 80, y: 45)].enumerated() {
        let first = a.convert(input, from: b)
        let second = b.convert(input, from: a)
        let key = String(index)
        r.record("first-" + key, [Double(first.x), Double(first.y)])
        r.record("second-" + key, [Double(second.x), Double(second.y)])
        r.record("firstFinite-" + key, [first.x.isFinite, first.y.isFinite])
        r.record("secondFinite-" + key, [second.x.isFinite, second.y.isFinite])
    }
}
