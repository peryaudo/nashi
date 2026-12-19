// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_linear_rgb_decode_extended(_ r: Recorder) {
    let sourceSpace = CGColorSpace(name: CGColorSpace.extendedSRGB)
    r.record("sourceName", sourceSpace?.name as String?)
    guard let source = sourceSpace else { return }
    let destinationSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)
    r.record("destinationName", destinationSpace?.name as String?)
    guard let destination = destinationSpace else { return }
    var values = (0...32).map { CGFloat($0) / 32 }
    let anchors: [Float] = [0.0031308, 0.03125, 0.04045, 1]
    for anchor in anchors {
        values += [CGFloat(anchor.nextDown.nextDown), CGFloat(anchor.nextDown), CGFloat(anchor),
                   CGFloat(anchor.nextUp), CGFloat(anchor.nextUp.nextUp)]
    }
    values += [-1.5, -0.5, -0.04045, 1.5]
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: [value, 0.25, 0.625, 0.37])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".output", converted?.components?.map { Double($0) })
    }
}
