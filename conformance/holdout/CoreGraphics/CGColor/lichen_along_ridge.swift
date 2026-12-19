// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_lichen_along_ridge(_ r: Recorder) {
    let sourceSpace = CGColorSpace(name: CGColorSpace.sRGB)
    r.record("sourceName", sourceSpace?.name as String?)
    guard let source = sourceSpace else { return }
    let destinationSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)
    r.record("destinationName", destinationSpace?.name as String?)
    guard let destination = destinationSpace else { return }
    let values: [CGFloat] = [0.002, 0.004, 0.021, 0.039, 0.041, 0.15, 0.32, 0.73]
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: [value, 0.42, 0.81, 0.59])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".output", converted?.components?.map { Double($0) })
    }
}
