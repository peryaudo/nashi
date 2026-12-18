// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_magnolia_bloom_trial(_ r: Recorder) {
    let source = CGColorSpaceCreateDeviceRGB()
    let destination = CGColorSpace(name: CGColorSpace.sRGB)!
    let intents: [CGColorRenderingIntent] = [.defaultIntent, .absoluteColorimetric, .relativeColorimetric, .perceptual, .saturation]
    for alpha: CGFloat in [0.1, 0.6, 0.9] {
        let original = CGColor(colorSpace: source, components: [0.25, 0.45, 0.65, alpha])!
        for (index, intent) in intents.enumerated() {
            let color = original.converted(to: destination, intent: intent, options: nil)
            let key = String(Double(alpha)) + "-" + String(index)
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
}
