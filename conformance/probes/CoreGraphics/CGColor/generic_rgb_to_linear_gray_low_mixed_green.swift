// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_generic_rgb_to_linear_gray_low_mixed_green(_ r: Recorder) {
    let destinationSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearGray" as CFString)
    r.record("destinationName", destinationSpace?.name as String?)
    guard let destination = destinationSpace else { return }
    let backgrounds: [(CGFloat, CGFloat)] = [
        (1.0 / 1024, 1.0 / 1024),
        (1.0 / 512, 3.0 / 1024),
        (3.0 / 1024, 1.0 / 512),
        (1.0 / 128, 1.0 / 64)
    ]
    let values: [CGFloat] = [
        0, 1.0 / 16384, 1.0 / 8192, 1.0 / 4096, 1.0 / 2048,
        1.0 / 1024, 3.0 / 2048, 1.0 / 512, 3.0 / 1024,
        1.0 / 256, 1.0 / 128, 1.0 / 64, 3.0 / 128, 31.0 / 1024
    ]
    for (backgroundIndex, background) in backgrounds.enumerated() {
        for (valueIndex, value) in values.enumerated() {
            let original = CGColor(red: background.0, green: value, blue: background.1, alpha: 0.61)
            let key = String(backgroundIndex) + "." + String(valueIndex)
            let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
            r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + ".output", converted?.components?.map { Double($0) })
        }
    }
}
