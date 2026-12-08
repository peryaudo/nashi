// SPDX-License-Identifier: Apache-2.0
// Q6: index(of: "ax") after an NSMutableString member was changed.
import Foundation
import ProbeKit

private func ms(_ s: String) -> NSMutableString { NSMutableString(string: s) }

func probe_Foundation_NSOrderedSet_q6_mutated_member_index_of_new_text(_ r: Recorder) {
    let m = ms("a")
    let s = NSOrderedSet(array: [m, "b"])
    m.append("x")
    let i = s.index(of: "ax")
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
}
