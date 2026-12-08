// SPDX-License-Identifier: Apache-2.0
// K7: whether Array(s) builds and gives [Any]; the count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_k7_array_init(_ r: Recorder) {
    let s = sset(["a", "b", "c"])
    let a: [Any] = Array(s)
    r.record("count", a.count)
}
