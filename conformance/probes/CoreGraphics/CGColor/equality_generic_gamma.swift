// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_equality_generic_gamma(_ r: Recorder) {
    let first = CGColor(gray: 0.4, alpha: 0.7)
    let second = CGColor(genericGrayGamma2_2Gray: 0.4, alpha: 0.7)
    r.record("equal", first == second)
    r.record("reverse", second == first)
    if first == second { r.record("hashEqual", first.hashValue == second.hashValue) }
    r.record("setCount", Set([first, second]).count)
    r.record("firstBits", first.components?.map { String(Double($0).bitPattern, radix: 16) })
    r.record("secondBits", second.components?.map { String(Double($0).bitPattern, radix: 16) })
}
