// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: == and hash of IndexSet([7, 50]) after insert(-2) against its formUnion with IndexSet(integer: -2).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_equatable_insert_negative_two_against_union(_ r: Recorder) {
    var a: IndexSet = [7, 50]
    a.insert(-2)
    let b = IndexSet([7, 50]).union(IndexSet(integer: -2))
    r.record("equal", a == b)
    r.record("hashEqual", a.hashValue == b.hashValue)
    r.record("aMembers", Array(a))
    r.record("bMembers", Array(b))
}
