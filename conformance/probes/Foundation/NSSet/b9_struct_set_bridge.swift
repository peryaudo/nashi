// SPDX-License-Identifier: Apache-2.0
// B9: a Swift Set<P> of a Hashable struct cast as NSSet: count, members back, contains, member, and the cast back.
import Foundation
import ProbeKit

/// A Swift struct of the probe: Hashable, not a class, not bridged.
private struct P: Hashable {
    let v: Int
    init(_ v: Int) { self.v = v }
}

func probe_Foundation_NSSet_b9_struct_set_bridge(_ r: Recorder) {
    let v: Set<P> = [P(1), P(2)]
    let s = v as NSSet
    r.record("count", s.count)
    r.record("any_is_p", s.anyObject() as? P != nil)
    r.record("contains", s.contains(P(1)))
    r.record("member_value", (s.member(P(1)) as? P)?.v)
    r.record("back_count", (s as? Set<P>)?.count)
}
