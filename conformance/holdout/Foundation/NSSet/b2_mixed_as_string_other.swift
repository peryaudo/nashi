// SPDX-License-Identifier: Apache-2.0
// B2: an NSSet of a string and NSNull() cast as? Set<String>: is nil and the count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_b2_mixed_as_string_other(_ r: Recorder) {
    let s = NSSet(array: [str("q"), NSNull()])
    let x = s as? Set<String>
    r.record("is_nil", x == nil)
    r.record("count", x?.count)
}
