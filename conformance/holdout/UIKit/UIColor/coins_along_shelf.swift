// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_coins_along_shelf(_ r: Recorder) {
    let settings: [(CGFloat, CGFloat)] = [(0.61, 0.72), (1.43, 0.36), (-0.31, 1.22)]
    for sector in 0...6 {
        let boundary = CGFloat(sector) / 6
        let hues = [boundary.nextDown, boundary, boundary.nextUp]
        for (hueIndex, hue) in hues.enumerated() {
            for (settingIndex, setting) in settings.enumerated() {
                let (saturation, brightness) = setting
                let color = UIColor(hue: hue, saturation: saturation, brightness: brightness, alpha: 0.67)
                let key = "\(sector).\(hueIndex).\(settingIndex)"
                r.record(key + ".bits", color.cgColor.components?.map { String(Double($0).bitPattern, radix: 16) })
            }
        }
    }
}
