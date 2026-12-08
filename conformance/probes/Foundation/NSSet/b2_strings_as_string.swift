// SPDX-License-Identifier: Apache-2.0
// B2: sset(["a", "b"]) cast as? Set<String>: is nil and the count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_b2_strings_as_string(_ r: Recorder) {
    let s = sset(["a", "b"])
    let x = s as? Set<String>
    r.record("is_nil", x == nil)
    r.record("count", x?.count)
    r.record("members", x.map { Array($0).sorted() })
}
