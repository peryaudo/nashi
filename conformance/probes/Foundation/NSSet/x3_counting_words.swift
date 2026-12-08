// SPDX-License-Identifier: Apache-2.0
// X3: a counted set of the words of the cat and the hat and the bat: count and counters.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_x3_counting_words(_ r: Recorder) {
    let c = NSCountedSet(capacity: 0)
    for w in "the cat and the hat and the bat".split(separator: " ") { c.add(str(String(w))) }
    r.record("count", c.count)
    r.record("the", c.count(for: "the"))
    r.record("and", c.count(for: "and"))
    r.record("cat", c.count(for: "cat"))
    r.record("dog", c.count(for: "dog"))
}
