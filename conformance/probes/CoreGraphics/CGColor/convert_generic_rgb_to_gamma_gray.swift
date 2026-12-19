// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_convert_generic_rgb_to_gamma_gray(_ r: Recorder) {
    let destination = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    let values: [[CGFloat]] = [[1, 0, 0], [0, 1, 0], [0, 0, 1], [0.18, 0.4, 0.6], [0.18, 0.18, 0.18]]
    for (index, value) in values.enumerated() {
        let original = CGColor(red: value[0], green: value[1], blue: value[2], alpha: 0.7)
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".present", converted != nil)
        r.record(key + ".space", converted?.colorSpace?.name as String?)
        r.record(key + ".components", converted?.components?.map { Double($0) })
        r.record(key + ".alpha", converted.map { Double($0.alpha) })
    }
}
