// SPDX-License-Identifier: Apache-2.0
// L1: member(_:) on an empty set: is nil.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_l1_member_on_empty(_ r: Recorder) {
    let s = NSSet()
    r.record("is_nil", s.member(str("a")) == nil)
}
