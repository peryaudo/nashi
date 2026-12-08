// SPDX-License-Identifier: Apache-2.0
// L3: contains on a set whose one member is \u{e9}, asked with "e\u{301}".
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_l3_composed_decomposed(_ r: Recorder) {
    let s = NSSet(array: [str("\u{e9}")])
    r.record("contains", s.contains("e\u{301}"))
}
