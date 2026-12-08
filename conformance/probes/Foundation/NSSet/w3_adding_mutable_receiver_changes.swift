// SPDX-License-Identifier: Apache-2.0
// W3: adding(_:) on an NSMutableSet, then the receiver gets another member: the result's count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// The elements of a Swift set that are strings, sorted.
private func hstrs(_ s: Set<AnyHashable>) -> [String] { s.compactMap { $0.base as? String }.sorted() }

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_w3_adding_mutable_receiver_changes(_ r: Recorder) {
    let m = mset(["a", "b"])
    let x = m.adding(str("c"))
    m.add(str("d"))
    r.record("count", x.count)
    r.record("members", hstrs(x))
}
