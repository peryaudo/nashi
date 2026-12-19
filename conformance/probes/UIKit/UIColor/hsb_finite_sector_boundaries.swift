// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_hsb_finite_sector_boundaries(_ r: Recorder) {
    let settings: [(CGFloat, CGFloat)] = [(0.37, 0.83), (1.25, 0.46), (-0.2, 1.1)]
    for sector in 0...6 {
        let boundary = CGFloat(sector) / 6
        let hues = [boundary.nextDown, boundary, boundary.nextUp]
        for (hueIndex, hue) in hues.enumerated() {
            for (settingIndex, setting) in settings.enumerated() {
                let (saturation, brightness) = setting
                let color = UIColor(hue: hue, saturation: saturation, brightness: brightness, alpha: 0.43)
                let key = "\(sector).\(hueIndex).\(settingIndex)"
                r.record(key + ".bits", color.cgColor.components?.map { String(Double($0).bitPattern, radix: 16) })
            }
        }
    }
}
