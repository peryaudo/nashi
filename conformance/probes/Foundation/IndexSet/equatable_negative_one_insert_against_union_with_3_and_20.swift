// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: == and hash of two sets whose range lists differ and one holds -1, the differing range in the middle of three.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_equatable_negative_one_insert_against_union_with_3_and_20(_ r: Recorder) {
    var a: IndexSet = [3, 20]
    a.insert(-1)
    let b = IndexSet([3, 20]).union(IndexSet(integer: -1))
    r.record("equalAB", a == b)
    r.record("equalBA", b == a)
    r.record("notEqualAB", a != b)
    r.record("hashEqual", a.hashValue == b.hashValue)
    r.record("aRanges", a.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("bRanges", b.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("aMembers", Array(a))
    r.record("bMembers", Array(b))
    r.record("aCount", a.count)
    r.record("bCount", b.count)
}
