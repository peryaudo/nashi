// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_equality_clear_different_values(_ r: Recorder) {
    let first = CGColor(gray: 0.4, alpha: 0)
    let second = CGColor(gray: 0.7, alpha: 0)
    r.record("equal", first == second)
    r.record("reverse", second == first)
    if first == second { r.record("hashEqual", first.hashValue == second.hashValue) }
    r.record("setCount", Set([first, second]).count)
    r.record("firstBits", first.components?.map { String(Double($0).bitPattern, radix: 16) })
    r.record("secondBits", second.components?.map { String(Double($0).bitPattern, radix: 16) })
}
