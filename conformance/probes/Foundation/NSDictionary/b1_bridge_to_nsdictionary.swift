// SPDX-License-Identifier: Apache-2.0
// B1: ["a": 1, "b": 2] as NSDictionary: the count, the class of a value and of the keys.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_b1_bridge_to_nsdictionary(_ r: Recorder) {
    let d = (["a": 1, "b": 2] as [String: Int]) as NSDictionary
    r.record("count", d.count)
    r.record("value_is_number", d.object(forKey: str("a")) is NSNumber)
    r.record("value", int(d.object(forKey: str("a"))))
    r.record("keys_are_strings", d.allKeys.allSatisfy { $0 is NSString })
}
