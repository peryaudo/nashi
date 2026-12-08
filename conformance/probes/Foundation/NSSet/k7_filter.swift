// SPDX-License-Identifier: Apache-2.0
// K7: whether s.filter { _ in true } builds and gives [Any]; the count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_k7_filter(_ r: Recorder) {
    let s = sset(["a", "b", "c"])
    let a: [Any] = s.filter { _ in true }
    r.record("count", a.count)
}
