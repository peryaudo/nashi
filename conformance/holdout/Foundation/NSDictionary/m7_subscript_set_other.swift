// SPDX-License-Identifier: Apache-2.0
// M7: the Any subscript of NSMutableDictionary sets a value: the count and the value.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_m7_subscript_set_other(_ r: Recorder) {
    let m = NSMutableDictionary()
    let key: Any = str("qq")
    m[key] = num(77)
    r.record("count", m.count)
    r.record("value", int(m[key]))
}
