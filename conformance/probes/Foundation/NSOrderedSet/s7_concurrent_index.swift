// SPDX-License-Identifier: Apache-2.0
// S7: index(_:ofObjectPassingTest:) with .concurrent over 0..<100: whether the result passes.
import Foundation
import ProbeKit

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// An ordered set of numbers made with init(array:).
private func onum(_ a: [Int]) -> NSOrderedSet { NSOrderedSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSOrderedSet_s7_concurrent_index(_ r: Recorder) {
    let s = onum(Array(0..<100))
    let i = s.index(.concurrent, ofObjectPassingTest: { x, _, _ in num(x) % 3 == 0 && num(x) > 0 })
    r.record("index_passes", i != NSNotFound && i % 3 == 0 && i > 0)
}
