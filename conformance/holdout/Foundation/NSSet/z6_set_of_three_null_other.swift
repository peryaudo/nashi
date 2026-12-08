// SPDX-License-Identifier: Apache-2.0
// Z6: an NSSet made from an array of five NSNull() and a string: count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_z6_set_of_three_null_other(_ r: Recorder) {
    r.record("count", NSSet(array: [NSNull(), NSNull(), str("s"), NSNull(), NSNull(), NSNull()]).count)
}
