// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of {NSNumber(value: 0)} with [false].
import Foundation
import ProbeKit

func probe_Foundation_NSSet_q1_isequalto_one_bool_other(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 0)])
    let o: Set<AnyHashable> = [false]
    r.record("equal", s.isEqual(to: o))
}
