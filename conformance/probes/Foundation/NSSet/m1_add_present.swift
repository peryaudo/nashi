// SPDX-License-Identifier: Apache-2.0
// M1: add(_:) of a present object: count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_m1_add_present(_ r: Recorder) {
    let m = mset(["a", "b"])
    m.add(str("a"))
    r.record("count", m.count)
}
