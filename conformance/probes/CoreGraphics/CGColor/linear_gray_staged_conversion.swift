// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_linear_gray_staged_conversion(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    let destination = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let intermediateSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)
    r.record("intermediateName", intermediateSpace?.name as String?)
    guard let intermediateSpace = intermediateSpace else { return }
    var values = (0...32).map { CGFloat($0) / 32 }
    let anchors: [Float] = [0.0031308, 0.04045, 1]
    for anchor in anchors {
        values += [CGFloat(anchor.nextDown.nextDown), CGFloat(anchor.nextDown), CGFloat(anchor),
                   CGFloat(anchor.nextUp), CGFloat(anchor.nextUp.nextUp)]
    }
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: [value, 0.37])!
        let intermediate = original.converted(to: intermediateSpace, intent: .defaultIntent, options: nil)
        let staged = intermediate?.converted(to: destination, intent: .defaultIntent, options: nil)
        let direct = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".intermediateBits", intermediate?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".stagedBits", staged?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".directBits", direct?.components?.map { String(Double($0).bitPattern, radix: 16) })
    }
}
