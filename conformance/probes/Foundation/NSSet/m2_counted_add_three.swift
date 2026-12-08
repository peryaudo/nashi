// SPDX-License-Identifier: Apache-2.0
// M2: add(_:) of a three times on a counted set: count and counter.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_m2_counted_add_three(_ r: Recorder) {
    let c = NSCountedSet(capacity: 0)
    c.add(str("a"))
    c.add(str("a"))
    c.add(str("a"))
    r.record("count", c.count)
    r.record("count_for_a", c.count(for: "a"))
}
