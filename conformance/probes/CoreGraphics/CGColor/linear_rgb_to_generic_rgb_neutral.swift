// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_linear_rgb_to_generic_rgb_neutral(_ r: Recorder) {
    let sourceSpace = CGColorSpace(name: "kCGColorSpaceExtendedLinearSRGB" as CFString)
    r.record("sourceName", sourceSpace?.name as String?)
    guard let source = sourceSpace else { return }
    let destination = CGColor(red: 0.3, green: 0.4, blue: 0.5, alpha: 1).colorSpace!
    r.record("destinationName", destination.name as String?)
    var values = (0...32).map { CGFloat($0) / 32 }
    let anchors: [Float] = [1.0 / 512.0, 1.0 / 32.0, 1]
    for anchor in anchors {
        values += [CGFloat(anchor.nextDown.nextDown), CGFloat(anchor.nextDown), CGFloat(anchor),
                   CGFloat(anchor.nextUp), CGFloat(anchor.nextUp.nextUp)]
    }
    values += [-0.125, -0.002, 0.0001, 0.001, 0.002, 0.004, 1.25]
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: [value, value, value, 0.37])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".space", converted?.colorSpace?.name as String?)
        r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".output", converted?.components?.map { Double($0) })
    }
}
