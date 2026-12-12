// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: == and hash of IndexSet([7, 50]) after insert(-1) against its formUnion with IndexSet(integer: -1).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_equatable_insert_negative_one_against_union_with_7_and_50(_ r: Recorder) {
    var a: IndexSet = [7, 50]
    a.insert(-1)
    let b = IndexSet([7, 50]).union(IndexSet(integer: -1))
    r.record("equal", a == b)
    r.record("hashEqual", a.hashValue == b.hashValue)
    r.record("aMembers", Array(a))
    r.record("bMembers", Array(b))
}
