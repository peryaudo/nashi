// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_winter_ravine_trial(_ r: Recorder) {
    let destination = CGColorSpace(name: CGColorSpace.sRGB)!
    let values: [[CGFloat]] = [[0.13, 0.34, 0.81], [0.81, 0.13, 0.34], [0.34, 0.81, 0.13], [0.81, 0.81, 0.13]]
    for (index, value) in values.enumerated() {
        let key = String(index)
        let original = CGColor(red: value[0], green: value[1], blue: value[2], alpha: 0.61)
        let converted = original.converted(to: destination, intent: .defaultIntent, options: nil)
        r.record(key + ".inputBits", original.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".outputBits", converted?.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(key + ".output", converted?.components?.map { Double($0) })
    }
}
