// SPDX-License-Identifier: Apache-2.0
// M1: add(_:) of two equal NSMutableStrings of another text: count and which the set holds.
import Foundation
import ProbeKit

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_m1_add_equal_not_identical_other(_ r: Recorder) {
    let first = mstr("plum")
    let second = mstr("plum")
    let m = mset(["pear"])
    m.add(first)
    m.add(second)
    r.record("count", m.count)
    r.record("holds_first", same(m.member(mstr("plum")), first))
    r.record("holds_second", same(m.member(mstr("plum")), second))
}
