// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: == and hash of IndexSet([5, 100]) after insert(-1) against its formUnion with IndexSet(integer: -1).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_equatable_insert_negative_one_against_union(_ r: Recorder) {
    var a: IndexSet = [5, 100]
    a.insert(-1)
    let b = IndexSet([5, 100]).union(IndexSet(integer: -1))
    r.record("equal", a == b)
    r.record("hashEqual", a.hashValue == b.hashValue)
    r.record("aRanges", a.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("bRanges", b.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("aMembers", Array(a))
    r.record("bMembers", Array(b))
}
