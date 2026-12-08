// SPDX-License-Identifier: Apache-2.0
// K9: whether value(forKey:) binds to Any without a cast; whether it is an NSSet.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_k9_value_forkey_type(_ r: Recorder) {
    let s = NSSet(array: [NSDictionary(object: num(1), forKey: str("k"))])
    let v: Any = s.value(forKey: "k")
    r.record("is_nsset", v is NSSet)
}
