// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_evening_marsh_trial(_ r: Recorder) {
    let destination = CGColorSpace(name: CGColorSpace.extendedGray)!
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let values: [[CGFloat]] = [[-0.35, 0.28, 0.64], [0.64, -0.35, 0.28], [0.28, 0.64, -0.35], [-0.55, -0.24, -0.11]]
    for (index, value) in values.enumerated() {
        let key = String(index)
        let original = CGColor(colorSpace: source, components: value + [0.61])!
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".output", converted?.components?.map { Double($0) })
    }
}
