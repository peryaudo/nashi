// SPDX-License-Identifier: Apache-2.0
// C2: init(object:) with a string: count and the member.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_c2_object_string(_ r: Recorder) {
    let s = NSSet(object: str("a"))
    r.record("count", s.count)
    r.record("member", s.anyObject() as? String)
}
