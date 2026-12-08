// SPDX-License-Identifier: Apache-2.0
// K7: s.map { $0 } on a set of five numbers: the count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_k7_map_other(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5])
    let a: [Any] = s.map { $0 }
    r.record("count", a.count)
}
