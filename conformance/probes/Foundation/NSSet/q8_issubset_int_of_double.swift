// SPDX-License-Identifier: Apache-2.0
// Q8: isSubset(of:) of NSSet(array: [NSNumber(value: 1)]) of [1.0].
import Foundation
import ProbeKit

func probe_Foundation_NSSet_q8_issubset_int_of_double(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 1)])
    let o: Set<AnyHashable> = [1.0]
    r.record("subset", s.isSubset(of: o))
}
