// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_rect_negative(_ r: Recorder) {
    let a = CALayer(), b = CALayer()
    let input = CGRect(x: 10, y: 20, width: -30, height: -40)
    do {
        let converted = a.convert(input, to: a)
        r.record("identity", [Double(converted.origin.x), Double(converted.origin.y), Double(converted.size.width), Double(converted.size.height)])
    }
    b.position = CGPoint(x: 40, y: 30)
    a.addSublayer(b)
    do {
        let converted = b.convert(input, to: a)
        r.record("translated", [Double(converted.origin.x), Double(converted.origin.y), Double(converted.size.width), Double(converted.size.height)])
    }
}
