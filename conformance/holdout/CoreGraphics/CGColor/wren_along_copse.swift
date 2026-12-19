// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_wren_along_copse(_ r: Recorder) {
    let sourceSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)
    r.record("sourceName", sourceSpace?.name as String?)
    guard let source = sourceSpace else { return }
    let destination = CGColor(red: 0.3, green: 0.4, blue: 0.5, alpha: 1).colorSpace!
    r.record("destinationName", destination.name as String?)
    let backgrounds: [CGFloat] = [3.0 / 8192, 5.0 / 8192]
    let values: [CGFloat] = [1.0 / 8192, 3.0 / 8192, 5.0 / 8192, 7.0 / 8192, 9.0 / 8192, 11.0 / 8192]
    for (backgroundIndex, background) in backgrounds.enumerated() {
        for (valueIndex, value) in values.enumerated() {
            let original = CGColor(colorSpace: source, components: [background, background, value, 0.54])!
            let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
            let key = String(backgroundIndex) + "." + String(valueIndex)
            r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + ".output", converted?.components?.map { Double($0) })
        }
    }
}
