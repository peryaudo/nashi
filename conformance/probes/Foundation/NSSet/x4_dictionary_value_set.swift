// SPDX-License-Identifier: Apache-2.0
// X4: an NSDictionary whose value is an NSSet compared with one holding an equal NSMutableSet.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_x4_dictionary_value_set(_ r: Recorder) {
    let a = NSDictionary(object: sset(["a", "b"]), forKey: str("k"))
    let b = NSDictionary(object: mset(["a", "b"]), forKey: str("k"))
    r.record("equal", a.isEqual(b))
}
