// SPDX-License-Identifier: Apache-2.0
// B4: [.firstEqual, .lastEqual] together (may end the process).
import Foundation
import ProbeKit

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// An ordered set of numbers made with init(array:).
private func onum(_ a: [Int]) -> NSOrderedSet { NSOrderedSet(array: a.map { NSNumber(value: $0) }) }

private func rng(_ l: Int, _ n: Int) -> NSRange { NSRange(location: l, length: n) }

func probe_Foundation_NSOrderedSet_b4_first_and_last_equal(_ r: Recorder) {
    let s = onum([11, 12, 13, 21])
    let i = s.index(of: NSNumber(value: 12), inSortedRange: rng(0, 4), options: [.firstEqual, .lastEqual], usingComparator: tens)
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
}
