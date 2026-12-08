// SPDX-License-Identifier: Apache-2.0
// C13: a Hashable Swift struct as a member: count of [P(4), P(5), P(4), P(4)].
import Foundation
import ProbeKit

/// A Swift struct of the probe: Hashable, not a class, not bridged.
private struct P: Hashable {
    let v: Int
    init(_ v: Int) { self.v = v }
}

func probe_Foundation_NSSet_c13_struct_hashable_other(_ r: Recorder) {
    let s = NSSet(array: [P(4), P(5), P(4), P(4)])
    r.record("count", s.count)
    r.record("any_is_p", s.anyObject() as? P != nil)
}
