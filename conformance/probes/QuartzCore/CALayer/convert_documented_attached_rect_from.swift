// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_documented_attached_rect_from(_ r: Recorder) {
    let a = CALayer(), b = CALayer()
    a.frame = CGRect(x: 0, y: 0, width: 640, height: 480)
    b.frame = a.frame
    b.transform = CATransform3DMakeScale(0.5, 0.5, 1)
    let parent = CALayer()
    parent.addSublayer(a)
    parent.addSublayer(b)
    let input = CGRect(x: 50, y: 50, width: 200, height: 200)
    do {
        let converted = a.convert(input, from: b)
        r.record("v0", [Double(converted.origin.x), Double(converted.origin.y), Double(converted.size.width), Double(converted.size.height)])
    }
    do {
        let converted = b.convert(input, from: a)
        r.record("v1", [Double(converted.origin.x), Double(converted.origin.y), Double(converted.size.width), Double(converted.size.height)])
    }
}
