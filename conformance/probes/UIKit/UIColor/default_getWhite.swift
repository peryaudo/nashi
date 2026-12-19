// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_default_getWhite(_ r: Recorder) {
    let color = UIColor()
    let name = "default"
    var v0: CGFloat = 11
    var v1: CGFloat = 12
    let ok = color.getWhite(&v0, alpha: &v1)
    let values = [v0, v1]
    r.record(name + ".success", ok)
    r.record(name + ".values", values.map { Double($0) })
    r.record(name + ".bits", values.map { String(Double($0).bitPattern, radix: 16) })
}
