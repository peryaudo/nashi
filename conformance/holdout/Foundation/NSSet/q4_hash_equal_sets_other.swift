// SPDX-License-Identifier: Apache-2.0
// Q4: whether hash of two equal sets of numbers, one immutable and one mutable, is equal.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_q4_hash_equal_sets_other(_ r: Recorder) {
    let m = NSMutableSet()
    for i in [5, 6, 7] { m.add(num(i)) }
    r.record("equal", nset([5, 6, 7]).hash == m.hash)
}
