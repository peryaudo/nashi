// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_convert_generic_rgb_nan_to_extended_srgb(_ r: Recorder) {
    let destination = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let values: [[CGFloat]] = [[.nan, 0.3, 0.6], [0.2, .nan, 0.6], [0.2, 0.3, .nan]]
    for (index, value) in values.enumerated() {
        let original = CGColor(red: value[0], green: value[1], blue: value[2], alpha: 0.7)
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".present", converted != nil)
        r.record(key + ".space", converted?.colorSpace?.name as String?)
        r.record(key + ".classification", converted?.components?.map { component -> String in
            if component.isNaN { return "nan" }
            if component == .infinity { return "infinity" }
            if component == -.infinity { return "-infinity" }
            return "finite"
        })
        r.record(key + ".finiteValues", converted?.components?.map { $0.isFinite ? Double($0) : nil })
    }
}
