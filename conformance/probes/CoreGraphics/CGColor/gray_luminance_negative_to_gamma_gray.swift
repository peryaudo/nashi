// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_gray_luminance_negative_to_gamma_gray(_ r: Recorder) {
    let destination = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let values: [[CGFloat]] = [[-0.5, 0.2, 0.7], [0.7, -0.5, 0.2], [0.2, 0.7, -0.5], [-0.7, -0.2, 0.6], [-0.9, -0.3, -0.1], [1.2, -0.2, 0.4], [0.4, 1.2, -0.2], [-0.2, 0.4, 1.2], [-0.04, 0.04, 0.04], [0.04, -0.04, 0.04], [0.04, 0.04, -0.04]]
    for (index, value) in values.enumerated() {
        let key = String(index)
        let original = CGColor(colorSpace: source, components: value + [0.61])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".output", converted?.components?.map { Double($0) })
    }
}
