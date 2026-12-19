// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_orchard_after_rain(_ r: Recorder) {
    let color = UIColor(red: 0.17, green: 0.32, blue: 0.89, alpha: 0.42)
    var v0: CGFloat = 11
    var v1: CGFloat = 12
    var v2: CGFloat = 13
    var v3: CGFloat = 14
    let ok = color.getRed(&v0, green: &v1, blue: &v2, alpha: &v3)
    let values = [v0, v1, v2, v3]
    r.record("value" + ".success", ok)
    r.record("value" + ".values", values.map { Double($0) })
    r.record("value" + ".bits", values.map { String(Double($0).bitPattern, radix: 16) })
}
