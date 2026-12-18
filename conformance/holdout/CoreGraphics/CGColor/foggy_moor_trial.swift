// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_foggy_moor_trial(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    let destination = CGColorSpace(name: CGColorSpace.sRGB)!
    let values: [CGFloat] = [0.503, 0.504, 0.505, 0.002, 0.004, 0.006, 0.039, 0.041, 0.06]
    for (index, value) in values.enumerated() {
        let original = CGColor(colorSpace: source, components: [value, 0.37])!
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
