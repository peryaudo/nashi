// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_sparrow_among_reeds(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let destination = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    let values: [CGFloat] = [.nan, .infinity, -.infinity]
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: [0.22, value, 0.74, 0.56])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".present", converted != nil)
        r.record(key + ".space", converted?.colorSpace?.name as String?)
        r.record(key + ".components", converted?.components?.map { component -> String in
            if component.isNaN { return "nan" }
            if component == .infinity { return "infinity" }
            if component == -.infinity { return "-infinity" }
            return "finite"
        })
        r.record(key + ".finiteValues", converted?.components?.map { $0.isFinite ? Double($0) : nil })
    }
}
