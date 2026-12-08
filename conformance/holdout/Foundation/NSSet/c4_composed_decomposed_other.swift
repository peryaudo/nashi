// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with U+00FC and u U+0308 as NSStrings: count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_c4_composed_decomposed_other(_ r: Recorder) {
    let s = NSSet(array: [str("\u{fc}"), str("u\u{308}")])
    r.record("count", s.count)
}
