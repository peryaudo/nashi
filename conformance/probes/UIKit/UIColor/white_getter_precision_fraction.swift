// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_white_getter_precision_fraction(_ r: Recorder) {
    let color = UIColor(white: 1.0 / 3.0, alpha: 0.7)
    var v0: CGFloat = 11
    var v1: CGFloat = 12
    let ok = color.getWhite(&v0, alpha: &v1)
    let values = [v0, v1]
    r.record("value" + ".success", ok)
    r.record("value" + ".values", values.map { Double($0) })
    r.record("value" + ".bits", values.map { String(Double($0).bitPattern, radix: 16) })
}
