// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_cabin_near_river(_ r: Recorder) {
    let colors: [UIColor] = [
        UIColor(red: 0.9, green: 0.3, blue: 0.7, alpha: 0.4),
        UIColor(red: 0.12, green: 0.7, blue: 0.4, alpha: 0.6)
    ]
    for (index, color) in colors.enumerated() {
        var v0: CGFloat = 11
        var v1: CGFloat = 12
        var v2: CGFloat = 13
        var v3: CGFloat = 14
        let ok = color.getHue(&v0, saturation: &v1, brightness: &v2, alpha: &v3)
        let values = [v0, v1, v2, v3]
        r.record(String(index) + ".success", ok)
        r.record(String(index) + ".values", values.map { Double($0) })
        r.record(String(index) + ".bits", values.map { String(Double($0).bitPattern, radix: 16) })
    }
}
