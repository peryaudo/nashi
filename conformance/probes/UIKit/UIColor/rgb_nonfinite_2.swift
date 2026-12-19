// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_rgb_nonfinite_2(_ r: Recorder) {
    let colors: [UIColor] = [
        UIColor(red: 0.2, green: 0.4, blue: .nan, alpha: 0.8),
        UIColor(red: 0.2, green: 0.4, blue: .infinity, alpha: 0.8),
        UIColor(red: 0.2, green: 0.4, blue: -.infinity, alpha: 0.8),
        UIColor(red: 0.2, green: 0.4, blue: -0.0, alpha: 0.8)
    ]
    for (index, color) in colors.enumerated() {
        let quartz = color.cgColor
        r.record(String(index) + ".space", quartz.colorSpace?.name as String?)
        r.record(String(index) + ".count", quartz.numberOfComponents)
        r.record(String(index) + ".components", quartz.components?.map { Double($0) })
        r.record(String(index) + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(String(index) + ".alpha", Double(quartz.alpha))
    }
}
