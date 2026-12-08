// SPDX-License-Identifier: Apache-2.0
// W3: adding(a) on a counted set holding a three times: count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_w3_adding_counted_present(_ r: Recorder) {
    r.record("count", cset(["a", "a", "a"]).adding(str("a")).count)
}
