// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_elm_branch_trial(_ r: Recorder) {
    let original = CGColor(red: 0.2, green: 1.0 / 3.0, blue: 0.8, alpha: 0.6)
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
