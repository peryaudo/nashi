// SPDX-License-Identifier: Apache-2.0
// O3: sort(comparator:) on the empty set: count.
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

/// String order.
private func strcmp(_ a: Any, _ b: Any) -> ComparisonResult {
    let x = txt(a), y = txt(b)
    return x < y ? .orderedAscending : (x == y ? .orderedSame : .orderedDescending)
}

func probe_Foundation_NSOrderedSet_o3_sort_empty(_ r: Recorder) {
    let m = NSMutableOrderedSet()
    m.sort(comparator: strcmp)
    r.record("count", m.count)
}
