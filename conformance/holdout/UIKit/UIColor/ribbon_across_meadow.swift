// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_ribbon_across_meadow(_ r: Recorder) {
    let colors: [UIColor] = [
        UIColor(hue: 0.07, saturation: 0.73, brightness: 0.91, alpha: 0.4),
        UIColor(hue: 0.29, saturation: 0.73, brightness: 0.91, alpha: 0.4),
        UIColor(hue: 0.49, saturation: 0.73, brightness: 0.91, alpha: 0.4),
        UIColor(hue: 0.59, saturation: 0.73, brightness: 0.91, alpha: 0.4),
        UIColor(hue: 0.79, saturation: 0.73, brightness: 0.91, alpha: 0.4),
        UIColor(hue: 0.94, saturation: 0.73, brightness: 0.91, alpha: 0.4)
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
