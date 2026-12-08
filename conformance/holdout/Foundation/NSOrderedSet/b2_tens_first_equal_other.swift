// SPDX-License-Identifier: Apache-2.0
// B2: tens order, 13 in 31, 32, 33, 34, .firstEqual.
import Foundation
import ProbeKit

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// An ordered set of numbers made with init(array:).
private func onum(_ a: [Int]) -> NSOrderedSet { NSOrderedSet(array: a.map { NSNumber(value: $0) }) }

/// Order by the tens digit: numbers 10 to 19 compare equal.
private func tens(_ a: Any, _ b: Any) -> ComparisonResult {
    let x = num(a) / 10, y = num(b) / 10
    return x < y ? .orderedAscending : (x == y ? .orderedSame : .orderedDescending)
}

private func rng(_ l: Int, _ n: Int) -> NSRange { NSRange(location: l, length: n) }

func probe_Foundation_NSOrderedSet_b2_tens_first_equal_other(_ r: Recorder) {
    let s = onum([21, 31, 32, 33, 41])
    let i = s.index(of: NSNumber(value: 33), inSortedRange: rng(0, 5), options: .firstEqual, usingComparator: tens)
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
}
