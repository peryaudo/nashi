// SPDX-License-Identifier: Apache-2.0
// S7: indexes(options: .concurrent) over 0..<60 passing the multiples of 5.
import Foundation
import ProbeKit

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// An ordered set of numbers made with init(array:).
private func onum(_ a: [Int]) -> NSOrderedSet { NSOrderedSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSOrderedSet_s7_concurrent_indexes_other(_ r: Recorder) {
    let s = onum(Array(0..<60))
    let ix = s.indexes(options: .concurrent, ofObjectsPassingTest: { x, _, _ in num(x) % 5 == 0 })
    r.record("indexes", Array(ix))
}
