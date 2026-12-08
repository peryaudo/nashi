// SPDX-License-Identifier: Apache-2.0
// B2: sset(["a", "b"]) cast as? Set<NSString>: is nil and the count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_b2_strings_as_nsstring(_ r: Recorder) {
    let s = sset(["a", "b"])
    let x = s as? Set<NSString>
    r.record("is_nil", x == nil)
    r.record("count", x?.count)
}
