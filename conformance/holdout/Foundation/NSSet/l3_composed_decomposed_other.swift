// SPDX-License-Identifier: Apache-2.0
// L3: contains on a set whose one member is U+00F6, asked with o U+0308.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_l3_composed_decomposed_other(_ r: Recorder) {
    let s = NSSet(array: [str("\u{f6}")])
    r.record("contains", s.contains("o\u{308}"))
}
