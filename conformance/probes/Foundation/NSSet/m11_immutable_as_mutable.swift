// SPDX-License-Identifier: Apache-2.0
// M11: NSSet(array:) as? NSMutableSet: is nil.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_m11_immutable_as_mutable(_ r: Recorder) {
    let s: AnyObject = sset(["a"])
    r.record("is_nil", (s as? NSMutableSet) == nil)
}
