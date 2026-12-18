// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_tundra_morning_trial(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.sRGB)!
    let destination = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    let values: [[CGFloat]] = [[0.13, 0.61, 0.87], [0.75, 0.24, 0.36]]
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: value + [0.63])!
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
