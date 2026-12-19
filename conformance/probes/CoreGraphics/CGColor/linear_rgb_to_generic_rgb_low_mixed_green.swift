// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_linear_rgb_to_generic_rgb_low_mixed_green(_ r: Recorder) {
    let sourceSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)
    r.record("sourceName", sourceSpace?.name as String?)
    guard let source = sourceSpace else { return }
    let destination = CGColor(red: 0.3, green: 0.4, blue: 0.5, alpha: 1).colorSpace!
    r.record("destinationName", destination.name as String?)
    let backgrounds: [CGFloat] = [1.0 / 4096, 1.0 / 2048]
    let values: [CGFloat] = [1.0 / 16384, 1.0 / 8192, 1.0 / 4096, 1.0 / 2048, 3.0 / 4096, 1.0 / 1024, 5.0 / 4096, 3.0 / 2048]
    for (backgroundIndex, background) in backgrounds.enumerated() {
        for (valueIndex, value) in values.enumerated() {
            let original = CGColor(colorSpace: source, components: [background, value, background, 0.37])!
            let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
            let key = String(backgroundIndex) + "." + String(valueIndex)
            r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + ".output", converted?.components?.map { Double($0) })
        }
    }
}
