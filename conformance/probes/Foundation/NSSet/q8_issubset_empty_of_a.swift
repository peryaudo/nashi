// SPDX-License-Identifier: Apache-2.0
// Q8: isSubset(of:) of NSSet() of ["a"].
import Foundation
import ProbeKit

func probe_Foundation_NSSet_q8_issubset_empty_of_a(_ r: Recorder) {
    let s = NSSet()
    let o: Set<AnyHashable> = ["a"]
    r.record("subset", s.isSubset(of: o))
}
