// SPDX-License-Identifier: Apache-2.0
// Q6: contains("ax") after an NSMutableString member was changed.
import Foundation
import ProbeKit

private func ms(_ s: String) -> NSMutableString { NSMutableString(string: s) }

func probe_Foundation_NSOrderedSet_q6_mutated_member_contains_new_text(_ r: Recorder) {
    let m = ms("a")
    let s = NSOrderedSet(array: [m, "b"])
    m.append("x")
    let i = s.contains("ax")
    r.record("contains", i)
}
