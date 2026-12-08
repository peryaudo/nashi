// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with "a" and "A": count (1 when equal as members, 2 when not).
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_c4_case(_ r: Recorder) {
    let s = NSSet(array: [str("a"), str("A")])
    r.record("count", s.count)
}
