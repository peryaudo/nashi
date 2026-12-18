// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_constant_black_copy(_ r: Recorder) {
    let original = CGColor.black
    let copied = original.copy(alpha: 0.4)
    r.record("spaceEqual", copied?.colorSpace == original.colorSpace)
    r.record("components", copied?.components?.map { Double($0) })
    r.record("bits", copied?.components?.map { String(Double($0).bitPattern, radix: 16) })
    r.record("alpha", copied.map { Double($0.alpha) })
    r.record("originalAlpha", Double(original.alpha))
}
