// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_convert_large_extended_srgb_to_extended_gray(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let destination = CGColorSpace(name: CGColorSpace.extendedGray)!
    let magnitudes: [CGFloat] = [1e8, 1e12, 1e15, 8e15, 1e16, 1.1e16, 1.13e16, 1.14e16, 1.19e16, 1.2e16, 1.3e16, 2e16, 1e18, 1e24, 1e38, 1e40]
    let values = magnitudes.flatMap { [$0, -$0] }
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: [value, 0.3, 0.6, 0.7])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".input", Double(value))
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
