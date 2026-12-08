// SPDX-License-Identifier: Apache-2.0
// B3: .insertionIndex in the empty set over (0, 0).
import Foundation
import ProbeKit

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// Numeric order.
private func numcmp(_ a: Any, _ b: Any) -> ComparisonResult {
    let x = num(a), y = num(b)
    return x < y ? .orderedAscending : (x == y ? .orderedSame : .orderedDescending)
}

private func rng(_ l: Int, _ n: Int) -> NSRange { NSRange(location: l, length: n) }

func probe_Foundation_NSOrderedSet_b3_empty_set_insertion(_ r: Recorder) {
    let i = NSOrderedSet().index(of: NSNumber(value: 1), inSortedRange: rng(0, 0), options: .insertionIndex, usingComparator: numcmp)
    r.record("index", i)
}
