// SPDX-License-Identifier: Apache-2.0
// V5: the set of one NSNumber that value(forKey: zzz) ended the process on, one step short of the call.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSSet_v5_value_forkey_unknown_short(_ r: Recorder) {
    let s = NSSet(array: [num(1)])
    r.record("count", s.count)
    r.record("contains", s.contains(num(1)))
}
