// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_create_extended_srgb_opposite_range(_ r: Recorder) {
    let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let color = CGColor(colorSpace: space, components: [1.5, -0.5, 0.3, -0.5])
    r.record("value" + ".present", color != nil)
    if let color = color {
        r.record("value" + ".components", color.components?.map { Double($0) })
        r.record("value" + ".bits", color.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record("value" + ".alpha", Double(color.alpha))
        r.record("value" + ".alphaBits", String(Double(color.alpha).bitPattern, radix: 16))
        r.record("value" + ".count", color.numberOfComponents)
        r.record("value" + ".spaceName", color.colorSpace?.name as String?)
        r.record("value" + ".spaceModel", color.colorSpace?.model.rawValue)
        r.record("value" + ".spaceCount", color.colorSpace?.numberOfComponents)
    }
    r.record("sameSpace", color?.colorSpace == space)
}
