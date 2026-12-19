// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_hsb_hue_multiplication_boundary(_ r: Recorder) {
    let boundary = CGFloat.greatestFiniteMagnitude / 6
    let magnitudes = [boundary.nextDown, boundary, boundary.nextUp, CGFloat.greatestFiniteMagnitude]
    for (index, hue) in (magnitudes + magnitudes.map { -$0 }).enumerated() {
        let color = UIColor(hue: hue, saturation: 0.6, brightness: 0.8, alpha: 0.7)
        let quartz = color.cgColor
        let key = String(index)
        r.record(key + ".hueBits", String(Double(hue).bitPattern, radix: 16))
        r.record(key + ".productFinite", (hue * 6).isFinite)
        r.record(key + ".space", quartz.colorSpace?.name as String?)
        r.record(key + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
    }
}
