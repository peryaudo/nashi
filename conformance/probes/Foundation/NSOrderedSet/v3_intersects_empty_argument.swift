// SPDX-License-Identifier: Apache-2.0
// V3: intersects(_:) a, b with the empty set.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v3_intersects_empty_argument(_ r: Recorder) {
    let x = oset(["a","b"]), y = NSOrderedSet()
    r.record("intersects", x.intersects(y))
}
