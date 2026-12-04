// SPDX-License-Identifier: Apache-2.0
// C1: init(objects:forKeys:) with a key repeated: the count, and which value the key keeps.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_c1_duplicate_keys_other(_ r: Recorder) {
    let d = NSDictionary(objects: [num(7), num(8), num(9), num(10)], forKeys: [str("x"), str("y"), str("x"), str("y")])
    r.record("count", d.count)
    r.record("value", int(d.object(forKey: str("x"))))
}
