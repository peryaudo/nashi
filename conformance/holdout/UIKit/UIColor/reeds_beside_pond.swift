// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_reeds_beside_pond(_ r: Recorder) {
    let hues: [CGFloat] = [-3.625, -1.125, -0.21875, 0.091, 0.281, 0.471, 0.651, 0.781, 0.961, 3.25]
    let settings: [(CGFloat, CGFloat)] = [(0.31, 0.87), (0.69, 0.21), (1.21, -0.32), (-0.19, 1.29), (0, -0.0)]
    for (hueIndex, hue) in hues.enumerated() {
        for (settingIndex, setting) in settings.enumerated() {
            let (saturation, brightness) = setting
            let color = UIColor(hue: hue, saturation: saturation, brightness: brightness, alpha: 0.39)
            let key = "\(hueIndex).\(settingIndex)"
            r.record(key + ".bits", color.cgColor.components?.map { String(Double($0).bitPattern, radix: 16) })
        }
    }
}
