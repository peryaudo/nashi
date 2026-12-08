// SPDX-License-Identifier: Apache-2.0
// M3: remove(_:) of an absent object, alone in its probe: count unchanged, or the call ends the process.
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

func probe_Foundation_NSSet_m3_remove_absent(_ r: Recorder) {
    let m = mset(["a", "b"])
    r.record("before", true)
    m.remove(str("z"))
    r.record("count", m.count)
}
