// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_convert_gamma_gray_to_generic_rgb(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    let destination = CGColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1).colorSpace!
    let values: [[CGFloat]] = [[0.01, 0.61], [0.18, 0.61], [0.5, 0.61], [1, 0.61]]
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
