// SPDX-License-Identifier: Apache-2.0
// V2: isEqual(_:) between an NSOrderedSet a, b and an NSArray a, b.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v2_isequal_array(_ r: Recorder) {
    let x = oset(["a", "b"])
    r.record("isEqual", x.isEqual(NSArray(array: ["a", "b"])))
}
