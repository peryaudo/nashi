// SPDX-License-Identifier: Apache-2.0
// M10: copy(), allObjects and a Swift Set taken before add(_:) and removeAllObjects(): the count of each afterwards.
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

func probe_Foundation_NSSet_m10_copies_before_change(_ r: Recorder) {
    let m = mset(["a", "b"])
    let c = m.copy() as? NSSet
    let all = m.allObjects
    let swift = m as! Set<String>
    m.add(str("c"))
    m.removeAllObjects()
    r.record("copy_count", c?.count ?? -1)
    r.record("allobjects_count", all.count)
    r.record("swift_count", swift.count)
}
