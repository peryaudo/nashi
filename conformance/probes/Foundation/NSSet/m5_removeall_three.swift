// SPDX-License-Identifier: Apache-2.0
// M5: removeAllObjects() on a set of three: count.
import Foundation
import ProbeKit

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_m5_removeall_three(_ r: Recorder) {
    let m = mset(["a", "b", "c"])
    m.removeAllObjects()
    r.record("count", m.count)
}
