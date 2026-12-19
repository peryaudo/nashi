// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_linear_decode_extended_srgb_saturation(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let destinationSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)
    r.record("destinationName", destinationSpace?.name as String?)
    guard let destination = destinationSpace else { return }
    var magnitudes: [CGFloat] = [1e8, 1e12, 1e15, 8e15, 1e16, 1.1e16, 1.13e16, 1.14e16, 1.19e16, 1.2e16, 1.3e16, 2e16, 1e18, 1e24, 1e38, 1e40]
    let anchors: [Float] = [1.1348349420568576e16, 1.197252e16]
    for anchor in anchors {
        magnitudes += [CGFloat(anchor.nextDown), CGFloat(anchor), CGFloat(anchor.nextUp)]
    }
    magnitudes.append(.infinity)
    let values = magnitudes.flatMap { [$0, -$0] }
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: [value, 0.3, 0.6, 0.7])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".present", converted != nil)
        r.record(key + ".space", converted?.colorSpace?.name as String?)
        r.record(key + ".classification", converted?.components?.map { component -> String in
            if component.isNaN { return "nan" }
            if component == .infinity { return "infinity" }
            if component == -.infinity { return "-infinity" }
            return "finite"
        })
        r.record(key + ".finiteValues", converted?.components?.map { $0.isFinite ? Double($0) : nil })
        r.record(key + ".finiteBits", converted?.components?.map { $0.isFinite ? String(Double($0).bitPattern, radix: 16) : nil })
    }
}
