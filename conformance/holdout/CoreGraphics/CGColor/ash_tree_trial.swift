// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_ash_tree_trial(_ r: Recorder) {
    let original = CGColor(red: 0.32, green: 0.5, blue: 0.7, alpha: 0.8)
    let destination = CGColorSpace(name: CGColorSpace.sRGB)!
    let color = original.converted(to: destination, intent: .defaultIntent, options: nil)
    r.record("converted" + ".present", color != nil)
    if let color = color {
        r.record("converted" + ".components", color.components?.map { Double($0) })
        r.record("converted" + ".bits", color.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record("converted" + ".alpha", Double(color.alpha))
        r.record("converted" + ".alphaBits", String(Double(color.alpha).bitPattern, radix: 16))
        r.record("converted" + ".count", color.numberOfComponents)
        r.record("converted" + ".spaceName", color.colorSpace?.name as String?)
        r.record("converted" + ".spaceModel", color.colorSpace?.model.rawValue)
        r.record("converted" + ".spaceCount", color.colorSpace?.numberOfComponents)
    }
}
