// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_cgcolor_outside_alpha(_ r: Recorder) {
    let base = CGColor(srgbRed: 0.2, green: 0.4, blue: 0.6, alpha: 0.7)
    let sources = [base.copy(alpha: -0.5)!, base.copy(alpha: 1.5)!]
    for (index, source) in sources.enumerated() {
        let color = UIColor(cgColor: source)
        let quartz = color.cgColor
        r.record(String(index) + ".space", quartz.colorSpace?.name as String?)
        r.record(String(index) + ".count", quartz.numberOfComponents)
        r.record(String(index) + ".components", quartz.components?.map { Double($0) })
        r.record(String(index) + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(String(index) + ".alpha", Double(quartz.alpha))
    }
}
