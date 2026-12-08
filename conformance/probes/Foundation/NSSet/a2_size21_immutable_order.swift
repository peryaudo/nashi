// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of an NSSet of the numbers 1 to 21 made with init(array:).
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_size21_immutable_order(_ r: Recorder) {
    let s = NSSet(array: (1...21).map { NSNumber(value: $0) })
    r.record("order", key(s.allObjects))
}
