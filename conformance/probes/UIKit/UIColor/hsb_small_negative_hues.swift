// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_hsb_small_negative_hues(_ r: Recorder) {
    let boundary: CGFloat = -1.0 / 6.0
    let inputs: [CGFloat] = [-0.000001, -0.01, -0.05, -0.1,
                             boundary.nextUp, boundary, boundary.nextDown,
                             -1, -2, -0.0, 0]
    for (index, hue) in inputs.enumerated() {
        let color = UIColor(hue: hue, saturation: 0.6, brightness: 0.8, alpha: 0.7)
        r.record(String(index) + ".hueBits", String(Double(hue).bitPattern, radix: 16))
        let quartz = color.cgColor
        r.record(String(index) + ".space", quartz.colorSpace?.name as String?)
        r.record(String(index) + ".components", quartz.components?.map { Double($0) })
        r.record(String(index) + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(String(index) + ".alpha", Double(quartz.alpha))
        r.record(String(index) + ".alphaBits", String(Double(quartz.alpha).bitPattern, radix: 16))
    }
}
