// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_lab_nonfinite_components(_ r: Recorder) {
    let inputs: [(String, [CGFloat])] = [
        ("l_nan", [CGFloat.nan, 0, 0, 1]),
        ("l_positive", [CGFloat.infinity, 0, 0, 1]),
        ("l_negative", [-CGFloat.infinity, 0, 0, 1]),
        ("a_nan", [50, CGFloat.nan, 0, 1]),
        ("a_positive", [50, CGFloat.infinity, 0, 1]),
        ("a_negative", [50, -CGFloat.infinity, 0, 1]),
        ("b_nan", [50, 0, CGFloat.nan, 1]),
        ("b_positive", [50, 0, CGFloat.infinity, 1]),
        ("b_negative", [50, 0, -CGFloat.infinity, 1]),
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
