// SPDX-License-Identifier: Apache-2.0
// W2: addingObjects(from:) of sset(["a", "b"]) with Set<AnyHashable>(["b", "c"]): count and members.
import Foundation
import ProbeKit

/// The elements of a Swift set that are strings, sorted.
private func hstrs(_ s: Set<AnyHashable>) -> [String] { s.compactMap { $0.base as? String }.sorted() }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_w2_swift_overlapping(_ r: Recorder) {
    let s = sset(["a", "b"])
    let x = s.addingObjects(from: Set<AnyHashable>(["b", "c"]))
    r.record("count", x.count)
    r.record("members", hstrs(x))
}
