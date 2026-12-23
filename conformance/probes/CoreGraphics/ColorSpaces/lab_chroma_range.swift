// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_lab_chroma_range(_ r: Recorder) {
    let inputs: [(String, [CGFloat])] = [
        ("a_m200", [50, -200, 0, 1]),
        ("a_m128", [50, -128, 0, 1]),
        ("a_m100", [50, -100, 0, 1]),
        ("a_100", [50, 100, 0, 1]),
        ("a_127", [50, 127, 0, 1]),
        ("a_128", [50, 128, 0, 1]),
        ("a_200", [50, 200, 0, 1]),
        ("b_m200", [50, 0, -200, 1]),
        ("b_m128", [50, 0, -128, 1]),
        ("b_m100", [50, 0, -100, 1]),
        ("b_100", [50, 0, 100, 1]),
        ("b_127", [50, 0, 127, 1]),
        ("b_128", [50, 0, 128, 1]),
        ("b_200", [50, 0, 200, 1]),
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
