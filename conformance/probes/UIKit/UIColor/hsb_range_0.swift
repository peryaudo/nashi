// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_hsb_range_0(_ r: Recorder) {
    let colors: [UIColor] = [
        UIColor(hue: 0.3, saturation: 0.6, brightness: 0.8, alpha: 0.5),
        UIColor(hue: -0.5, saturation: 0.6, brightness: 0.8, alpha: 0.5),
        UIColor(hue: 1.5, saturation: 0.6, brightness: 0.8, alpha: 0.5)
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
