// SPDX-License-Identifier: Apache-2.0
// C10: init(object:forKey:) with a number and the key "q": the count and the value.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_c10_object_forKey_other(_ r: Recorder) {
    let d = NSDictionary(object: num(12), forKey: str("q"))
    r.record("count", d.count)
    r.record("value", int(d.object(forKey: str("q"))))
}
