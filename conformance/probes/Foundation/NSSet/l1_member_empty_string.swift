// SPDX-License-Identifier: Apache-2.0
// L1: member(_:) on the set a, b, c with the empty string: is nil and the text.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_l1_member_empty_string(_ r: Recorder) {
    let s = sset(["a", "b", "c"])
    let m = s.member(str(""))
    r.record("is_nil", m == nil)
    r.record("text", m as? String)
}
