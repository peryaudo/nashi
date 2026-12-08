// SPDX-License-Identifier: Apache-2.0
// B11: AnyHashable of an NSSet of two numbers: whether the base is NSSet and is Set<AnyHashable>.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_b11_anyhashable_base_other(_ r: Recorder) {
    let a = AnyHashable(nset([1, 2]))
    r.record("base_is_nsset", a.base is NSSet)
    r.record("base_is_swift_set", a.base is Set<AnyHashable>)
}
