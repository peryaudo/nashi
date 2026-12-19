// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_twigs_across_trail(_ r: Recorder) {
    let hues: [CGFloat] = [0.79, .nan, .infinity, -.infinity]
    let saturations: [CGFloat] = [0.43, .nan, .infinity, -.infinity]
    let brightnesses: [CGFloat] = [0.91, .nan, .infinity, -.infinity]
    for (h, hue) in hues.enumerated() {
        for (s, saturation) in saturations.enumerated() {
            for (b, brightness) in brightnesses.enumerated() {
                let color = UIColor(hue: hue, saturation: saturation, brightness: brightness, alpha: 0.48)
                let quartz = color.cgColor
                let key = String(h) + "." + String(s) + "." + String(b)
                r.record(key + ".space", quartz.colorSpace?.name as String?)
                r.record(key + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
            }
        }
    }
}
