// SPDX-License-Identifier: Apache-2.0
// X3: a counted set of the words of a b a c a b: count and counters.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_x3_counting_words_other(_ r: Recorder) {
    let c = NSCountedSet(capacity: 0)
    for w in "a b a c a b".split(separator: " ") { c.add(str(String(w))) }
    r.record("count", c.count)
    r.record("a", c.count(for: "a"))
    r.record("b", c.count(for: "b"))
    r.record("z", c.count(for: "z"))
}
