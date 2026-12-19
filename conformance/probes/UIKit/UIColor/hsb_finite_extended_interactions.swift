// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_hsb_finite_extended_interactions(_ r: Recorder) {
    let hues: [CGFloat] = [-2.875, -1.0625, -0.1875, 0.071, 0.257, 0.433, 0.617, 0.739, 0.927, 2.125]
    let settings: [(CGFloat, CGFloat)] = [(0.23, 0.91), (0.79, 0.31), (1.37, -0.43), (-0.27, 1.19), (0, -0.0)]
    for (hueIndex, hue) in hues.enumerated() {
        for (settingIndex, setting) in settings.enumerated() {
            let (saturation, brightness) = setting
            let color = UIColor(hue: hue, saturation: saturation, brightness: brightness, alpha: 0.57)
            let key = "\(hueIndex).\(settingIndex)"
            r.record(key + ".bits", color.cgColor.components?.map { String(Double($0).bitPattern, radix: 16) })
        }
    }
}
