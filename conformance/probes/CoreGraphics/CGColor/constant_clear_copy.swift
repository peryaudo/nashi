// SPDX-License-Identifier: Apache-2.0
// The iOS compiler rejects CGColor.clear; use explicit gray and alpha values.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_constant_clear_copy(_ r: Recorder) {
    let original = CGColor(gray: 0, alpha: 0)
    let copied = original.copy(alpha: 0.4)
    r.record("spaceEqual", copied?.colorSpace == original.colorSpace)
    r.record("components", copied?.components?.map { Double($0) })
    r.record("bits", copied?.components?.map { String(Double($0).bitPattern, radix: 16) })
    r.record("alpha", copied.map { Double($0.alpha) })
    r.record("originalAlpha", Double(original.alpha))
}
