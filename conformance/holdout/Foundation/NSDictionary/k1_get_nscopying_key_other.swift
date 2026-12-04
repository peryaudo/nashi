// SPDX-License-Identifier: Apache-2.0
// K1: reading d[k] on an NSDictionary with k declared any NSCopying.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_k1_get_nscopying_key_other(_ r: Recorder) {
    let d = native([("zz", num(42)), ("q", num(0))])
    let k: any NSCopying = str("zz")
    let v = d[k]
    r.record("value", int(v))
}
