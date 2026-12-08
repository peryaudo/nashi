// SPDX-License-Identifier: Apache-2.0
// L1: contains(_:) on an empty set.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_l1_contains_on_empty(_ r: Recorder) {
    let s = NSSet()
    r.record("contains", s.contains(str("a")))
}
