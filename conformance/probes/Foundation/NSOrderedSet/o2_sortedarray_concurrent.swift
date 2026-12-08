// SPDX-License-Identifier: Apache-2.0
// O2: sortedArray(options: .concurrent) on 9, 2, 40, 7 by value.
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// An ordered set of numbers made with init(array:).
private func onum(_ a: [Int]) -> NSOrderedSet { NSOrderedSet(array: a.map { NSNumber(value: $0) }) }

/// Numeric order.
private func numcmp(_ a: Any, _ b: Any) -> ComparisonResult {
    let x = num(a), y = num(b)
    return x < y ? .orderedAscending : (x == y ? .orderedSame : .orderedDescending)
}

func probe_Foundation_NSOrderedSet_o2_sortedarray_concurrent(_ r: Recorder) {
    let s = onum([9, 2, 40, 7])
    r.record("sorted", s.sortedArray(options: .concurrent, usingComparator: numcmp).map { txt($0) })
}
