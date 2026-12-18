// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_convert_extended_roundtrip(_ r: Recorder) {
    let source = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let destination = CGColorSpace(name: CGColorSpace.sRGB)!
    let original = CGColor(colorSpace: source, components: [-0.5, 0.4, 1.5, 0.7])!
    let clipped = original.converted(to: destination, intent: .defaultIntent, options: nil)
    let restored = clipped?.converted(to: source, intent: .defaultIntent, options: nil)
    r.record("forward" + ".present", clipped != nil)
    if let color = clipped {
        r.record("forward" + ".components", color.components?.map { Double($0) })
        r.record("forward" + ".bits", color.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record("forward" + ".alpha", Double(color.alpha))
        r.record("forward" + ".alphaBits", String(Double(color.alpha).bitPattern, radix: 16))
        r.record("forward" + ".count", color.numberOfComponents)
        r.record("forward" + ".spaceName", color.colorSpace?.name as String?)
        r.record("forward" + ".spaceModel", color.colorSpace?.model.rawValue)
        r.record("forward" + ".spaceCount", color.colorSpace?.numberOfComponents)
    }
    r.record("back" + ".present", restored != nil)
    if let color = restored {
        r.record("back" + ".components", color.components?.map { Double($0) })
        r.record("back" + ".bits", color.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record("back" + ".alpha", Double(color.alpha))
        r.record("back" + ".alphaBits", String(Double(color.alpha).bitPattern, radix: 16))
        r.record("back" + ".count", color.numberOfComponents)
        r.record("back" + ".spaceName", color.colorSpace?.name as String?)
        r.record("back" + ".spaceModel", color.colorSpace?.model.rawValue)
        r.record("back" + ".spaceCount", color.colorSpace?.numberOfComponents)
    }
}
