// SPDX-License-Identifier: Apache-2.0
// X3: whether contains and index(of:) agree with the new positions after sort(comparator:) on 50 numbers.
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

/// Numeric order.
private func numcmp(_ a: Any, _ b: Any) -> ComparisonResult {
    let x = num(a), y = num(b)
    return x < y ? .orderedAscending : (x == y ? .orderedSame : .orderedDescending)
}

func probe_Foundation_NSOrderedSet_x3_sorted_index_of_each_member(_ r: Recorder) {
    let m = NSMutableOrderedSet()
    for i in (0..<50).map({ ($0 * 7) % 50 }) { m.add(NSNumber(value: i)) }
    m.sort(comparator: numcmp)
    var ok = true
    for i in 0..<m.count where !m.contains(m.object(at: i)) || m.index(of: m.object(at: i)) != i { ok = false }
    r.record("agree", ok)
    r.record("sorted", mem(m) == (0..<50).map { String($0) })
}
