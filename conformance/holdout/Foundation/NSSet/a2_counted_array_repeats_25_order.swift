// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of NSCountedSet(array:) of the numbers 1 to 25, each twice.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_counted_array_repeats_25_order(_ r: Recorder) {
    let a = (1...25).map { NSNumber(value: $0) }
    let s = NSCountedSet(array: a + a)
    r.record("order", key(s.allObjects))
}
