// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with an NSString and an NSMutableString of a: count (1 when equal as members, 2 when not).
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

func probe_Foundation_NSSet_c4_string_mutable_string(_ r: Recorder) {
    let s = NSSet(array: [str("a"), mstr("a")])
    r.record("count", s.count)
}
