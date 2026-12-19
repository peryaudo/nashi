// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_getHue_rgb(_ r: Recorder) {
    let colors: [UIColor] = [
        UIColor(red: 1, green: 0, blue: 0, alpha: 0.7),
        UIColor(red: 0, green: 1, blue: 0, alpha: 0.7),
        UIColor(red: 0, green: 0, blue: 1, alpha: 0.7),
        UIColor(red: 0, green: 1, blue: 1, alpha: 0.7),
        UIColor(red: 1, green: 0, blue: 1, alpha: 0.7),
        UIColor(red: 1, green: 1, blue: 0, alpha: 0.7),
        UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 0.7),
        UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7),
        UIColor(red: 0.6, green: 0.4, blue: 0.2, alpha: 0.7),
        UIColor(red: 0.8, green: 0.2, blue: 0.5, alpha: 0.7)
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
