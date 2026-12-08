// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of NSCountedSet(array:) of the numbers 1 to 16.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_counted_array_16_order(_ r: Recorder) {
    let s = NSCountedSet(array: (1...16).map { NSNumber(value: $0) })
    r.record("order", key(s.allObjects))
}
