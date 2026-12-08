// SPDX-License-Identifier: Apache-2.0
// X1: NSSet(array:) of an NSArray with repeats: count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_x1_set_from_array_repeats(_ r: Recorder) {
    let a = NSArray(array: [str("a"), str("b"), str("a"), str("c"), str("b")])
    r.record("count", NSSet(array: a as! [Any]).count)
}
