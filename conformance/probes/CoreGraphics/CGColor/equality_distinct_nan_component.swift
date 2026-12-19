// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_equality_distinct_nan_component(_ r: Recorder) {
    let first = CGColor(gray: .nan, alpha: 0.5)
    let second = CGColor(gray: .nan, alpha: 0.5)
    r.record("identical", first === second)
    r.record("firstNaN", first.components?[0].isNaN)
    r.record("secondNaN", second.components?[0].isNaN)
    r.record("sameBits", first.components?.map { Double($0).bitPattern } == second.components?.map { Double($0).bitPattern })
    r.record("equal", first == second)
    r.record("reverse", second == first)
    if first == second { r.record("hashEqual", first.hashValue == second.hashValue) }
    r.record("setCount", Set([first, second]).count)
}
