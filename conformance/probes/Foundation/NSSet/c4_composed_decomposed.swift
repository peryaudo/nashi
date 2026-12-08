// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with "\u{e9}" and "e\u{301}" as NSStrings: count (1 when equal as members, 2 when not).
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_c4_composed_decomposed(_ r: Recorder) {
    let s = NSSet(array: [str("\u{e9}"), str("e\u{301}")])
    r.record("count", s.count)
}
