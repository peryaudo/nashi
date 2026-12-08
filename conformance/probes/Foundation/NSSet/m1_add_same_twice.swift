// SPDX-License-Identifier: Apache-2.0
// M1: add(_:) of the same object twice: count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_m1_add_same_twice(_ r: Recorder) {
    let m = NSMutableSet()
    let o = str("a")
    m.add(o)
    m.add(o)
    r.record("count", m.count)
}
