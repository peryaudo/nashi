// SPDX-License-Identifier: Apache-2.0
// E8: objects(passingTest:) with a test that always answers false: count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_e8_passing_none(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5, 6])
    r.record("count", s.objects(passingTest: { _, _ in false }).count)
}
