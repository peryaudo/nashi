// SPDX-License-Identifier: Apache-2.0
// E8: objects(options: .concurrent, passingTest:) with a test for even numbers: count and members.
import Foundation
import ProbeKit

/// The elements of a Swift set that are numbers, as integers, sorted.
private func hints(_ s: Set<AnyHashable>) -> [Int] { s.compactMap { ($0.base as? NSNumber)?.intValue ?? ($0.base as? Int) }.sorted() }

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_e8_options_concurrent(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5, 6])
    let o = s.objects(options: .concurrent, passingTest: { x, _ in ((x as? NSNumber)?.intValue ?? 1) % 2 == 0 })
    r.record("count", o.count)
    r.record("members", hints(o))
}
