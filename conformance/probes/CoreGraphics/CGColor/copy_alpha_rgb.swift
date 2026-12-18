// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_copy_alpha_rgb(_ r: Recorder) {
    let original = CGColor(red: 0.1, green: 1.0 / 3.0, blue: 0.7, alpha: 0.4)
    let inputs: [CGFloat] = [0.2, 0.4, -0.5, 1.5, .nan]
    for (index, alpha) in inputs.enumerated() {
        let color = original.copy(alpha: alpha)
        let key = String(index)
        r.record(key + ".identical", color === original)
        r.record(key + ".equal", color == original)
        r.record(key + ".sameSpace", color?.colorSpace == original.colorSpace)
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
    r.record("originalAlpha", Double(original.alpha))
}
