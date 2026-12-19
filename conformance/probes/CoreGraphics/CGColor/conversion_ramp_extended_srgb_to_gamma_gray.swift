// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_conversion_ramp_extended_srgb_to_gamma_gray(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let destination = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    var values = (0...32).map { CGFloat($0) / 32 }
    let anchors: [Float] = [0.0031308, 0.04045, 1]
    for anchor in anchors {
        values += [CGFloat(anchor.nextDown.nextDown), CGFloat(anchor.nextDown),
                   CGFloat(anchor), CGFloat(anchor.nextUp), CGFloat(anchor.nextUp.nextUp)]
    }
    values += [-1.25, -1, -0.5, -0.125, -0.04045, -0.0031308, 1.125, 1.5]
    for (index, value) in values.enumerated() {
        let key = String(index)
        let original = CGColor(colorSpace: source, components: [value, 0.25, 0.625, 0.37])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".output", converted?.components?.map { Double($0) })
    }
}
