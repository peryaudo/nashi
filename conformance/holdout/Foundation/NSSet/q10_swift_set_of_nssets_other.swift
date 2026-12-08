// SPDX-License-Identifier: Apache-2.0
// Q10: a Swift Set<NSSet> of three equal NSSets of numbers: its count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_q10_swift_set_of_nssets_other(_ r: Recorder) {
    let s: Set<NSSet> = [nset([1, 2]), nset([2, 1]), nset([1, 2])]
    r.record("count", s.count)
}
