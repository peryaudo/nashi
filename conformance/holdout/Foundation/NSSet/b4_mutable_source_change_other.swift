// SPDX-License-Identifier: Apache-2.0
// B4: an NSMutableSet of three cast as! Set<String>, then emptied: the Swift set's count and members.
import Foundation
import ProbeKit

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_b4_mutable_source_change_other(_ r: Recorder) {
    let m = mset(["x", "y", "z"])
    let x = m as! Set<String>
    m.removeAllObjects()
    r.record("count", x.count)
    r.record("members", Array(x).sorted())
}
