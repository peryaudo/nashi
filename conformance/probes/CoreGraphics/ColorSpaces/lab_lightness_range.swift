// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_lab_lightness_range(_ r: Recorder) {
    let inputs: [(String, [CGFloat])] = [
        ("l_m10", [-10, 0, 0, 1]),
        ("l_0", [0, 0, 0, 1]),
        ("l_100", [100, 0, 0, 1]),
        ("l_150", [150, 0, 0, 1]),
    ]
    guard let source = CGColorSpace(name: CGColorSpace.genericLab),
          let srgb = CGColorSpace(name: CGColorSpace.sRGB),
          let extended = CGColorSpace(name: CGColorSpace.extendedSRGB) else {
        r.record("available", false)
        return
    }
    for (key, components) in inputs {
        let color = CGColor(colorSpace: source, components: components)
        r.record(key + ".accepted", color != nil)
        r.record(key + ".components", color?.components?.map { Double($0) })
        for (name, destination) in [("srgb", srgb), ("extended", extended)] {
            let converted = color?.converted(to: destination, intent: .defaultIntent, options: nil)
            let values = converted?.components?.map { Double($0) }
            // A nil or non-finite result has no tolerance, so it is recorded exactly.
            if let values, values.allSatisfy({ $0.isFinite }) {
                r.record(key + "." + name, values, as: .color)
            } else {
                r.record(key + "." + name, values)
            }
        }
    }
}
