// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_oaks_across_valley(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let destination = CGColorSpace(name: CGColorSpace.extendedGray)!
    let magnitudes: [CGFloat] = [5e14, 9e15, 1.12e16, 1.15e16, 1.195e16, 1.25e16, 3e16, 1e20, 2e38]
    let values = magnitudes.flatMap { [$0, -$0] }
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: [value, 0.35, 0.64, 0.45])!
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
