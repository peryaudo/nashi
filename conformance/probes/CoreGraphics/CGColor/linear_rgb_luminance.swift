// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_linear_rgb_luminance(_ r: Recorder) {
    let sourceSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)
    r.record("sourceName", sourceSpace?.name as String?)
    guard let source = sourceSpace else { return }
    let destinationSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearGray" as CFString)
    r.record("destinationName", destinationSpace?.name as String?)
    guard let destination = destinationSpace else { return }
    let values: [[CGFloat]] = [[1, 0, 0], [0, 1, 0], [0, 0, 1], [0.1, 0.3, 0.9], [0.9, 0.1, 0.3], [0.3, 0.9, 0.1], [0.05, 0.7, 0.4], [0.7, 0.4, 0.05], [0.4, 0.05, 0.7], [0.2, 0.2, 0.8], [0.8, 0.2, 0.2], [0.2, 0.8, 0.2], [0.125, 0.5, 0.875], [0.8, 0.7, 0.6], [0.01, 0.03, 0.05], [-0.2, 0.5, 1.3]]
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: value + [0.61])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".output", converted?.components?.map { Double($0) })
    }
}
