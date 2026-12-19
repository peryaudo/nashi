// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_moss_along_stairway(_ r: Recorder) {
    let boundary: CGFloat = -1.0 / 6.0
    let inputs: [CGFloat] = [-0.000003, -0.02, -0.07, -0.13,
                             boundary.nextUp, boundary, boundary.nextDown,
                             -3, -4, -0.0, 0]
    for (index, hue) in inputs.enumerated() {
        let color = UIColor(hue: hue, saturation: 0.72, brightness: 0.91, alpha: 0.42)
        r.record(String(index) + ".hueBits", String(Double(hue).bitPattern, radix: 16))
        let quartz = color.cgColor
        r.record(String(index) + ".space", quartz.colorSpace?.name as String?)
        r.record(String(index) + ".components", quartz.components?.map { Double($0) })
        r.record(String(index) + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(String(index) + ".alpha", Double(quartz.alpha))
        r.record(String(index) + ".alphaBits", String(Double(quartz.alpha).bitPattern, radix: 16))
    }
}
