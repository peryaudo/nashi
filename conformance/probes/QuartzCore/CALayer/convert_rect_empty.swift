// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_rect_empty(_ r: Recorder) {
    let a = CALayer(), b = CALayer()
    let input = CGRect(x: 10, y: 20, width: 0, height: 0)
    r.record("identity", a.convert(input, to: a))
    b.position = CGPoint(x: 40, y: 30)
    a.addSublayer(b)
    r.record("translated", b.convert(input, to: a))
}
