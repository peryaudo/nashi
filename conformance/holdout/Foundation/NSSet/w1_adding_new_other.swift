// SPDX-License-Identifier: Apache-2.0
// W1: adding(_:) on {x} with y: the result and the receiver's count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// The elements of a Swift set that are strings, sorted.
private func hstrs(_ s: Set<AnyHashable>) -> [String] { s.compactMap { $0.base as? String }.sorted() }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_w1_adding_new_other(_ r: Recorder) {
    let s = sset(["x"])
    let x = s.adding(str("y"))
    r.record("count", x.count)
    r.record("members", hstrs(x))
    r.record("receiver_count", s.count)
}
