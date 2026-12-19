// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_convert_extended_srgb_to_generic_rgb(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let destination = CGColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1).colorSpace!
    let values: [[CGFloat]] = [[1, 0, 0, 0.61], [0, 1, 0, 0.61], [0, 0, 1, 0.61], [0.18, 0.4, 0.6, 0.61]]
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: value)!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".present", converted != nil)
        r.record(key + ".space", converted?.colorSpace?.name as String?)
        r.record(key + ".components", converted?.components?.map { Double($0) })
        r.record(key + ".alpha", converted.map { Double($0.alpha) })
    }
}
