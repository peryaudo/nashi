// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_garden_by_fence(_ r: Recorder) {
    let colors: [UIColor] = [
        UIColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 0.5),
        UIColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 0.6)
    ]
    for (index, color) in colors.enumerated() {
        var v0: CGFloat = 11
        var v1: CGFloat = 12
        let ok = color.getWhite(&v0, alpha: &v1)
        let values = [v0, v1]
        r.record(String(index) + ".success", ok)
        r.record(String(index) + ".values", values.map { Double($0) })
        r.record(String(index) + ".bits", values.map { String(Double($0).bitPattern, radix: 16) })
    }
}
