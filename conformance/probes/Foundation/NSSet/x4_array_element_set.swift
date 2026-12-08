// SPDX-License-Identifier: Apache-2.0
// X4: an NSArray holding an NSSet compared with one holding an equal NSMutableSet.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_x4_array_element_set(_ r: Recorder) {
    let a = NSArray(array: [sset(["a", "b"])])
    let b = NSArray(array: [mset(["a", "b"])])
    r.record("equal", a.isEqual(b))
}
