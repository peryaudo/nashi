// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of the mutableCopy() of NSSet(array:) of the numbers 1 to 21.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_mset_mutablecopy_21_order(_ r: Recorder) {
    let src = NSSet(array: (1...21).map { NSNumber(value: $0) })
    let s = src.mutableCopy() as! NSMutableSet
    r.record("order", key(s.allObjects))
}
