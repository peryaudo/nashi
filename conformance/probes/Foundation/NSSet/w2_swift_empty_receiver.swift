// SPDX-License-Identifier: Apache-2.0
// W2: addingObjects(from:) of NSSet() with Set<AnyHashable>(["a", "b"]): count and members.
import Foundation
import ProbeKit

/// The elements of a Swift set that are strings, sorted.
private func hstrs(_ s: Set<AnyHashable>) -> [String] { s.compactMap { $0.base as? String }.sorted() }

func probe_Foundation_NSSet_w2_swift_empty_receiver(_ r: Recorder) {
    let s = NSSet()
    let x = s.addingObjects(from: Set<AnyHashable>(["a", "b"]))
    r.record("count", x.count)
    r.record("members", hstrs(x))
}
