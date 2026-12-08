// SPDX-License-Identifier: Apache-2.0
// B9: a Swift Set<P> of three cast as NSSet: count, contains, member, cast back.
import Foundation
import ProbeKit

/// A Swift struct of the probe: Hashable, not a class, not bridged.
private struct P: Hashable {
    let v: Int
    init(_ v: Int) { self.v = v }
}

func probe_Foundation_NSSet_b9_struct_set_bridge_other(_ r: Recorder) {
    let v: Set<P> = [P(7), P(8), P(9)]
    let s = v as NSSet
    r.record("count", s.count)
    r.record("any_is_p", s.anyObject() as? P != nil)
    r.record("contains", s.contains(P(8)))
    r.record("member_value", (s.member(P(8)) as? P)?.v)
    r.record("back_count", (s as? Set<P>)?.count)
}
