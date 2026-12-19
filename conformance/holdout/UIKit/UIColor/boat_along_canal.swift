// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_boat_along_canal(_ r: Recorder) {
    let original = UIColor(red: 0.9, green: 0.2, blue: 0.4, alpha: 0.65)
    let inputs: [CGFloat] = [0.3, -0.2, 1.3]
    for (index, input) in inputs.enumerated() {
        let color = original.withAlphaComponent(input)
        let quartz = color.cgColor
        r.record(String(index) + ".space", quartz.colorSpace?.name as String?)
        r.record(String(index) + ".count", quartz.numberOfComponents)
        r.record(String(index) + ".components", quartz.components?.map { Double($0) })
        r.record(String(index) + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(String(index) + ".alpha", Double(quartz.alpha))
    }
}
