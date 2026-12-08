// SPDX-License-Identifier: Apache-2.0
// B3: .insertionIndex of 5 over the empty range (2, 0).
import Foundation
import ProbeKit

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// An ordered set of numbers made with init(array:).
private func onum(_ a: [Int]) -> NSOrderedSet { NSOrderedSet(array: a.map { NSNumber(value: $0) }) }

/// Numeric order.
private func numcmp(_ a: Any, _ b: Any) -> ComparisonResult {
    let x = num(a), y = num(b)
    return x < y ? .orderedAscending : (x == y ? .orderedSame : .orderedDescending)
}

private func rng(_ l: Int, _ n: Int) -> NSRange { NSRange(location: l, length: n) }

func probe_Foundation_NSOrderedSet_b3_range_2_0_insertion_5(_ r: Recorder) {
    let s = onum([1, 3, 5, 7])
    let i = s.index(of: NSNumber(value: 5), inSortedRange: rng(2, 0), options: .insertionIndex, usingComparator: numcmp)
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
}
