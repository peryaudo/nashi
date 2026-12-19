// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_hsb_getter_precision(_ r: Recorder) {
    let color = UIColor(hue: 0.1, saturation: 1.0 / 3.0, brightness: 0.7, alpha: 1.0 / 3.0)
    var v0: CGFloat = 11
    var v1: CGFloat = 12
    var v2: CGFloat = 13
    var v3: CGFloat = 14
    let ok = color.getHue(&v0, saturation: &v1, brightness: &v2, alpha: &v3)
    let values = [v0, v1, v2, v3]
    r.record("value" + ".success", ok)
    r.record("value" + ".values", values.map { Double($0) })
    r.record("value" + ".bits", values.map { String(Double($0).bitPattern, radix: 16) })
}
