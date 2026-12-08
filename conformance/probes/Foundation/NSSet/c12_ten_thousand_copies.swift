// SPDX-License-Identifier: Apache-2.0
// C12: NSSet(array:) of 10000 copies of one string: count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_c12_ten_thousand_copies(_ r: Recorder) {
    let s = NSSet(array: Array(repeating: str("a") as Any, count: 10000))
    r.record("count", s.count)
}
