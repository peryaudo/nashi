// SPDX-License-Identifier: Apache-2.0
// K1: assigning m[k] = v on an NSMutableDictionary with k declared any NSCopying.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_k1_set_mutable_nscopying_key(_ r: Recorder) {
    let m = NSMutableDictionary()
    let k: any NSCopying = str("a")
    m[k] = num(2)
    r.record("count", m.count)
    r.record("value", int(m.object(forKey: str("a"))))
}
