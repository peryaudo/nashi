// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with an NSArray and an NSMutableArray of the same strings: count (1 when equal as members, 2 when not).
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_c4_array_mutable_array(_ r: Recorder) {
    let s = NSSet(array: [NSArray(array: [str("a"), str("b")]), NSMutableArray(array: [str("a"), str("b")])])
    r.record("count", s.count)
}
