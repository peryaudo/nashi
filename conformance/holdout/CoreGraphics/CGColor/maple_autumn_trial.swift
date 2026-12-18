// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_maple_autumn_trial(_ r: Recorder) {
    let original = CGColor(gray: 0.27, alpha: 0.63)
    let color = original.copy(alpha: -0.25)
    r.record("sameSpace", color?.colorSpace == original.colorSpace)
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
