// SPDX-License-Identifier: Apache-2.0
// W2: addingObjects(from:) of {p, q, r} with the Swift set [r, s]: count and members.
import Foundation
import ProbeKit

/// The elements of a Swift set that are strings, sorted.
private func hstrs(_ s: Set<AnyHashable>) -> [String] { s.compactMap { $0.base as? String }.sorted() }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_w2_swift_overlapping_other(_ r: Recorder) {
    let s = sset(["p", "q", "r"])
    let x = s.addingObjects(from: Set<AnyHashable>(["r", "s"]))
    r.record("count", x.count)
    r.record("members", hstrs(x))
}
