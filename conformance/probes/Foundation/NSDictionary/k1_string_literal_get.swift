// SPDX-License-Identifier: Apache-2.0
// K1: reading d["a"] with a string literal on an NSDictionary.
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

func probe_Foundation_NSDictionary_k1_string_literal_get(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(2))])
    let v = d["a"]
    r.record("value", int(v))
}
