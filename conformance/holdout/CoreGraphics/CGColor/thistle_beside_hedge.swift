// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_thistle_beside_hedge(_ r: Recorder) {
    let sourceSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)
    r.record("sourceName", sourceSpace?.name as String?)
    guard let source = sourceSpace else { return }
    let destinationSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearGray" as CFString)
    r.record("destinationName", destinationSpace?.name as String?)
    guard let destination = destinationSpace else { return }
    let values: [[CGFloat]] = [[0.13, 0.7, 0.26], [0.66, 0.12, 0.43], [-0.4, 0.3, 1.2]]
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: value + [0.52])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".output", converted?.components?.map { Double($0) })
    }
}
