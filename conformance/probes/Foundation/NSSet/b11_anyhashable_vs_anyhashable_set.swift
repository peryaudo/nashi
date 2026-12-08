// SPDX-License-Identifier: Apache-2.0
// B11: whether AnyHashable(NSSet) is == to AnyHashable(Set<AnyHashable>) of the same member.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_b11_anyhashable_vs_anyhashable_set(_ r: Recorder) {
    let a = AnyHashable(sset(["a"]))
    let b = AnyHashable(Set<AnyHashable>(["a"]))
    r.record("equal", a == b)
}
