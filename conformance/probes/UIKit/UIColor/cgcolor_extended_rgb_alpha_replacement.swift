// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_cgcolor_extended_rgb_alpha_replacement(_ r: Recorder) {
    let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let base = CGColor(colorSpace: space, components: [-0.25, 0.4, 1.3, 0.7])!
    let inputs: [CGFloat] = [-0.5, 1.5, .nan]
    let original = UIColor(cgColor: base)
    for (index, input) in inputs.enumerated() {
        let key = String(index)
        let changed = original.withAlphaComponent(input)
        let quartz = changed.cgColor
        r.record(key + ".space", quartz.colorSpace?.name as String?)
        r.record(key + ".components", quartz.components?.map { Double($0) })
        r.record(key + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".alpha", Double(quartz.alpha))
        r.record(key + ".alphaBits", String(Double(quartz.alpha).bitPattern, radix: 16))
        r.record(key + ".identical", original === changed)
    }
}
