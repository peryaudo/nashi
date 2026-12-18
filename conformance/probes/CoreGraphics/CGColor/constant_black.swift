// SPDX-License-Identifier: Apache-2.0
// The iOS compiler rejects CGColor.black; use explicit gray and alpha values.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_constant_black(_ r: Recorder) {
    let color: CGColor? = CGColor(gray: 0, alpha: 1)
    let other = CGColor(gray: 0, alpha: 1)
    r.record("identical", color === other)
    r.record("genericEqual", color == CGColor(gray: 0, alpha: 1))
    r.record("gammaEqual", color == CGColor(genericGrayGamma2_2Gray: 0, alpha: 1))
    r.record("constant" + ".present", color != nil)
    if let color = color {
        r.record("constant" + ".components", color.components?.map { Double($0) })
        r.record("constant" + ".bits", color.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record("constant" + ".alpha", Double(color.alpha))
        r.record("constant" + ".alphaBits", String(Double(color.alpha).bitPattern, radix: 16))
        r.record("constant" + ".count", color.numberOfComponents)
        r.record("constant" + ".spaceName", color.colorSpace?.name as String?)
        r.record("constant" + ".spaceModel", color.colorSpace?.model.rawValue)
        r.record("constant" + ".spaceCount", color.colorSpace?.numberOfComponents)
    }
}
