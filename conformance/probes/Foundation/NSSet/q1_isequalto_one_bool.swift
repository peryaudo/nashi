// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of NSSet(array: [NSNumber(value: 1)]) with the Swift set [true].
import Foundation
import ProbeKit

func probe_Foundation_NSSet_q1_isequalto_one_bool(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 1)])
    let o: Set<AnyHashable> = [true]
    r.record("equal", s.isEqual(to: o))
}
