// SPDX-License-Identifier: Apache-2.0
// B11: whether AnyHashable(nsset).base is NSSet and is Set<AnyHashable>.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_b11_anyhashable_base(_ r: Recorder) {
    let a = AnyHashable(sset(["a"]))
    r.record("base_is_nsset", a.base is NSSet)
    r.record("base_is_swift_set", a.base is Set<AnyHashable>)
}
