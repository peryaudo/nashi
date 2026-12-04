// SPDX-License-Identifier: Apache-2.0
// A2: the order of allKeys of a dictionary made from the NSString keys "a" to "h" in ascending order.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_a2_string_keys_order(_ r: Recorder) {
    let names = ["a", "b", "c", "d", "e", "f", "g", "h"]
    let d = NSDictionary(objects: names.indices.map { num($0) }, forKeys: names.map { str($0) })
    r.record("order", d.allKeys.map { ($0 as? String) ?? "?" })
}
