// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of NSSet(array: [NSNumber(value: 1)]) with the Swift set [1.0].
import Foundation
import ProbeKit

func probe_Foundation_NSSet_q1_isequalto_one_double(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 1)])
    let o: Set<AnyHashable> = [1.0]
    r.record("equal", s.isEqual(to: o))
}
