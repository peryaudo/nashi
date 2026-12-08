// SPDX-License-Identifier: Apache-2.0
// E8: objects(passingTest:) on the numbers 10 to 15 with a test for numbers above 12: count and members.
import Foundation
import ProbeKit

/// The elements of a Swift set that are numbers, as integers, sorted.
private func hints(_ s: Set<AnyHashable>) -> [Int] { s.compactMap { ($0.base as? NSNumber)?.intValue ?? ($0.base as? Int) }.sorted() }

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_e8_passing_even_other(_ r: Recorder) {
    let s = nset([10, 11, 12, 13, 14, 15])
    let o = s.objects(passingTest: { x, _ in ((x as? NSNumber)?.intValue ?? 0) > 12 })
    r.record("count", o.count)
    r.record("members", hints(o))
}
