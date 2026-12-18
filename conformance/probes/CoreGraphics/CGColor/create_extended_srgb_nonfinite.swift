// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_create_extended_srgb_nonfinite(_ r: Recorder) {
    let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let inputs: [CGFloat] = [.nan, .infinity, -.infinity, -0.0]
    for (index, input) in inputs.enumerated() {
        let component = CGColor(colorSpace: space, components: [input, 0.3, 0.6, 0.5])
        let alpha = CGColor(colorSpace: space, components: [0.3, 0.4, 0.6, input])
        let key = String(index)
        r.record(key + "-component" + ".present", component != nil)
        if let color = component {
            r.record(key + "-component" + ".components", color.components?.map { Double($0) })
            r.record(key + "-component" + ".bits", color.components?.map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + "-component" + ".alpha", Double(color.alpha))
            r.record(key + "-component" + ".alphaBits", String(Double(color.alpha).bitPattern, radix: 16))
            r.record(key + "-component" + ".count", color.numberOfComponents)
            r.record(key + "-component" + ".spaceName", color.colorSpace?.name as String?)
            r.record(key + "-component" + ".spaceModel", color.colorSpace?.model.rawValue)
            r.record(key + "-component" + ".spaceCount", color.colorSpace?.numberOfComponents)
        }
        r.record(key + "-alpha" + ".present", alpha != nil)
        if let color = alpha {
            r.record(key + "-alpha" + ".components", color.components?.map { Double($0) })
            r.record(key + "-alpha" + ".bits", color.components?.map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + "-alpha" + ".alpha", Double(color.alpha))
            r.record(key + "-alpha" + ".alphaBits", String(Double(color.alpha).bitPattern, radix: 16))
            r.record(key + "-alpha" + ".count", color.numberOfComponents)
            r.record(key + "-alpha" + ".spaceName", color.colorSpace?.name as String?)
            r.record(key + "-alpha" + ".spaceModel", color.colorSpace?.model.rawValue)
            r.record(key + "-alpha" + ".spaceCount", color.colorSpace?.numberOfComponents)
        }
    }
}
