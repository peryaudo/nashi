// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_getRed_gray(_ r: Recorder) {
    let colors: [UIColor] = [
        UIColor(white: 0, alpha: 0.7),
        UIColor(white: 0.18, alpha: 0.7),
        UIColor(white: 0.5, alpha: 0.7),
        UIColor(white: 1, alpha: 0.7),
        UIColor(white: -0.5, alpha: 0.7),
        UIColor(white: 1.5, alpha: 0.7)
    ]
    for (index, color) in colors.enumerated() {
        var v0: CGFloat = 11
        var v1: CGFloat = 12
        var v2: CGFloat = 13
        var v3: CGFloat = 14
        let ok = color.getRed(&v0, green: &v1, blue: &v2, alpha: &v3)
        let values = [v0, v1, v2, v3]
        r.record(String(index) + ".success", ok)
        r.record(String(index) + ".values", values.map { Double($0) })
        r.record(String(index) + ".bits", values.map { String(Double($0).bitPattern, radix: 16) })
    }
}
