// SPDX-License-Identifier: Apache-2.0
// A2: whether the NSNumber keys 0 to 7 given in descending order give the same order of allKeys as ascending.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_a2_descending_same_order_numbers(_ r: Recorder) {
    let up = NSDictionary(objects: (0..<8).map { num($0) }, forKeys: (0..<8).map { num($0) })
    let down = NSDictionary(objects: (0..<8).reversed().map { num($0) }, forKeys: (0..<8).reversed().map { num($0) })
    r.record("same", up.allKeys.map { int($0) ?? -1 } == down.allKeys.map { int($0) ?? -1 })
}
