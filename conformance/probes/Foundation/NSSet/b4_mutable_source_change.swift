// SPDX-License-Identifier: Apache-2.0
// B4: an NSMutableSet cast as! Set<String>, then the mutable set changed: the Swift set's count and members.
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

func probe_Foundation_NSSet_b4_mutable_source_change(_ r: Recorder) {
    let m = mset(["a", "b"])
    let x = m as! Set<String>
    m.add(str("c"))
    m.remove(str("a"))
    r.record("count", x.count)
    r.record("members", Array(x).sorted())
}
