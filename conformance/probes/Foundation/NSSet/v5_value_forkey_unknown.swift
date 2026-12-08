// SPDX-License-Identifier: Apache-2.0
// V5: value(forKey: zzz) on a set of one NSNumber, alone in its probe: the result, or the call ends the process.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSSet_v5_value_forkey_unknown(_ r: Recorder) {
    let s = NSSet(array: [num(1)])
    r.record("before", true)
    let v = s.value(forKey: "zzz")
    r.record("is_nsset", v is NSSet)
    r.record("count", (v as? NSSet)?.count)
}
