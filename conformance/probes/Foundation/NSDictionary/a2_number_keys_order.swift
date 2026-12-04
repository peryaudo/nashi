// SPDX-License-Identifier: Apache-2.0
// A2: the order of allKeys of a dictionary made from the NSNumber keys 0 to 7 in ascending order.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_a2_number_keys_order(_ r: Recorder) {
    let d = NSDictionary(objects: (0..<8).map { num($0 * 10) }, forKeys: (0..<8).map { num($0) })
    r.record("order", d.allKeys.map { int($0) ?? -1 })
}
