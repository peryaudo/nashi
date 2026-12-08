// SPDX-License-Identifier: Apache-2.0
// B2: an NSSet of the strings 1, 2 cast as? Set<Int>: is nil and the count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_b2_strings_as_int_other(_ r: Recorder) {
    let s = sset(["1", "2"])
    let x = s as? Set<Int>
    r.record("is_nil", x == nil)
    r.record("count", x?.count)
}
