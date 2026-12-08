// SPDX-License-Identifier: Apache-2.0
// O2: sortedArray(options: .stable) on 35, 12, 31, 14, 33 by the tens digit.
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

/// Order by the tens digit: numbers 10 to 19 compare equal.
private func tens(_ a: Any, _ b: Any) -> ComparisonResult {
    let x = num(a) / 10, y = num(b) / 10
    return x < y ? .orderedAscending : (x == y ? .orderedSame : .orderedDescending)
}

func probe_Foundation_NSOrderedSet_o2_sortedarray_stable_other(_ r: Recorder) {
    let s = onum([35, 12, 31, 14, 33])
    r.record("sorted", s.sortedArray(options: .stable, usingComparator: tens).map { txt($0) })
}
