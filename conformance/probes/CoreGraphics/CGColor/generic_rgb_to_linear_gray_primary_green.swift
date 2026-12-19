// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_generic_rgb_to_linear_gray_primary_green(_ r: Recorder) {
    let destinationSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearGray" as CFString)
    r.record("destinationName", destinationSpace?.name as String?)
    guard let destination = destinationSpace else { return }
    var values = (0...32).map { CGFloat($0) / 32 }
    values += (1...32).map { CGFloat($0) / 1024 }
    values += [1.0 / 16384, 1.0 / 8192, 1.0 / 4096, 1.0 / 2048]
    let anchors: [Float] = [1.0 / 512.0, 1.0 / 32.0, 0.04045, 1]
    for anchor in anchors {
        values += [CGFloat(anchor.nextDown.nextDown), CGFloat(anchor.nextDown),
                   CGFloat(anchor), CGFloat(anchor.nextUp), CGFloat(anchor.nextUp.nextUp)]
    }
    for (index, value) in values.enumerated() {
        let original = CGColor(red: 0, green: value, blue: 0, alpha: 0.61)
        let key = String(index)
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".output", converted?.components?.map { Double($0) })
    }
}
