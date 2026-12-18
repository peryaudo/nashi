// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_convert_extended_srgb_to_gamma_gray(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let destination = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    let values: [[CGFloat]] = [[1, 0, 0], [0, 1, 0], [0, 0, 1], [0, 0, 0], [1, 1, 1], [0.5, 0.5, 0.5], [0.2, 0.4, 0.6]]
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: value + [0.37])!
        let color = original.converted(to: destination, intent: .defaultIntent, options: nil)
        let key = String(index)
        r.record(key + ".identical", color === original)
        r.record(key + ".equal", color == original)
        r.record(key + ".destinationEqual", color?.colorSpace == destination)
        r.record(key + ".present", color != nil)
        if let color = color {
            r.record(key + ".components", color.components?.map { Double($0) })
            r.record(key + ".bits", color.components?.map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + ".alpha", Double(color.alpha))
            r.record(key + ".alphaBits", String(Double(color.alpha).bitPattern, radix: 16))
            r.record(key + ".count", color.numberOfComponents)
            r.record(key + ".spaceName", color.colorSpace?.name as String?)
            r.record(key + ".spaceModel", color.colorSpace?.model.rawValue)
            r.record(key + ".spaceCount", color.colorSpace?.numberOfComponents)
        }
    }
}
