// SPDX-License-Identifier: Apache-2.0
// M2: add(_:) of x five times on a counted set: count and counter.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_m2_counted_add_three_other(_ r: Recorder) {
    let c = NSCountedSet(capacity: 0)
    for _ in 0..<5 { c.add(str("x")) }
    r.record("count", c.count)
    r.record("count_for_x", c.count(for: "x"))
}
