// SPDX-License-Identifier: Apache-2.0
// O3: sort(options: .stable) on 21, 13, 11, 22 by the tens digit.
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// The members of an ordered set read by index, as text.
private func mem(_ s: NSOrderedSet) -> [String] { (0..<s.count).map { txt(s.object(at: $0)) } }

/// A mutable ordered set of numbers filled with add(_:).
private func mnum(_ a: [Int]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(NSNumber(value: x)) }
    return m
}

/// Order by the tens digit: numbers 10 to 19 compare equal.
private func tens(_ a: Any, _ b: Any) -> ComparisonResult {
    let x = num(a) / 10, y = num(b) / 10
    return x < y ? .orderedAscending : (x == y ? .orderedSame : .orderedDescending)
}

func probe_Foundation_NSOrderedSet_o3_sort_stable(_ r: Recorder) {
    let m = mnum([21, 13, 11, 22])
    m.sort(options: .stable, usingComparator: tens)
    r.record("members", mem(m))
}
