// SPDX-License-Identifier: Apache-2.0
// Q2: index(of:) of an NSMutableString "c".
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

private func ms(_ s: String) -> NSMutableString { NSMutableString(string: s) }

func probe_Foundation_NSOrderedSet_q2_index_of_equal_mutable_string(_ r: Recorder) {
    let i = oset(["a", "b", "c"]).index(of: ms("c"))
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
}
