// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_copy_rgb(_ r: Recorder) {
    let original = CGColor(red: 0.1, green: 1.0 / 3.0, blue: 0.7, alpha: 0.4)
    let color = original.copy()
    r.record("identical", color === original)
    r.record("equal", color == original)
    r.record("copy" + ".present", color != nil)
    if let color = color {
        r.record("copy" + ".components", color.components?.map { Double($0) })
        r.record("copy" + ".bits", color.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record("copy" + ".alpha", Double(color.alpha))
        r.record("copy" + ".alphaBits", String(Double(color.alpha).bitPattern, radix: 16))
        r.record("copy" + ".count", color.numberOfComponents)
        r.record("copy" + ".spaceName", color.colorSpace?.name as String?)
        r.record("copy" + ".spaceModel", color.colorSpace?.model.rawValue)
        r.record("copy" + ".spaceCount", color.colorSpace?.numberOfComponents)
    }
}
