// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of NSSet(array: [NSNumber(value: 1)]) with the Swift set ["1"].
import Foundation
import ProbeKit

func probe_Foundation_NSSet_q1_isequalto_one_string(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 1)])
    let o: Set<AnyHashable> = ["1"]
    r.record("equal", s.isEqual(to: o))
}
