// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of NSMutableSet(objects:count:) of the numbers 1 to 13.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_mset_objects_13_order(_ r: Recorder) {
    let a: [AnyObject] = (1...13).map { NSNumber(value: $0) }
    let s = a.withUnsafeBufferPointer { NSMutableSet(objects: $0.baseAddress!, count: $0.count) }
    r.record("order", key(s.allObjects))
}
