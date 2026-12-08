// SPDX-License-Identifier: Apache-2.0
// X2: whether objects(at:) with every index equals array on 50 numbers.
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

func probe_Foundation_NSOrderedSet_x2_objects_at_all_equals_array(_ r: Recorder) {
    let m = NSMutableOrderedSet()
    for i in (0..<50).map({ ($0 * 7) % 50 }) { m.add(NSNumber(value: i)) }
    let all = m.objects(at: IndexSet(integersIn: 0..<m.count)).map { txt($0) }
    r.record("equal", all == m.array.map { txt($0) })
}
