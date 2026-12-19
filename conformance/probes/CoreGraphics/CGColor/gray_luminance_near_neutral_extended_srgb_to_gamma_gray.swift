// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_gray_luminance_near_neutral_extended_srgb_to_gamma_gray(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let destination = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    let levels: [Float] = [0.0031308, 0.04045, 0.18, 0.5, 0.9]
    for (index, level) in levels.enumerated() {
        let center = CGFloat(level)
        let lower = CGFloat(level.nextDown)
        let upper = CGFloat(level.nextUp)
        let values = [[center, center, center], [upper, center, center],
                      [center, upper, center], [center, center, upper],
                      [lower, center, center], [center, lower, center],
                      [center, center, lower], [lower, center, upper]]
        for (sample, value) in values.enumerated() {
            let original = CGColor(colorSpace: source, components: value + [0.61])!
            let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
            let key = String(index) + "-" + String(sample)
            r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + ".output", converted?.components?.map { Double($0) })
        }
    }
}
