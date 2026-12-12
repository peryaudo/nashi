// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: == and hash of two sets whose range lists differ and one holds -1, equal counts and a different member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_equatable_negative_one_insert_against_other_member_same_count(_ r: Recorder) {
    var a: IndexSet = [7, 50]
    a.insert(-1)
    let b: IndexSet = [7, 50, 62]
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
