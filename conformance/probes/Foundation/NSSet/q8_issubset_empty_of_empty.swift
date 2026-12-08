// SPDX-License-Identifier: Apache-2.0
// Q8: isSubset(of:) of NSSet() of [].
import Foundation
import ProbeKit

func probe_Foundation_NSSet_q8_issubset_empty_of_empty(_ r: Recorder) {
    let s = NSSet()
    let o: Set<AnyHashable> = []
    r.record("subset", s.isSubset(of: o))
}
