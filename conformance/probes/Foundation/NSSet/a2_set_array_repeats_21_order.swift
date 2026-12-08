// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of NSSet(array:) of the numbers 1 to 21, each twice.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_set_array_repeats_21_order(_ r: Recorder) {
    let a = (1...21).map { NSNumber(value: $0) }
    let s = NSSet(array: a + a)
    r.record("order", key(s.allObjects))
}
