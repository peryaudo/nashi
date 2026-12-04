// SPDX-License-Identifier: Apache-2.0
// L4: value(forKey: "@allKeys") on a dictionary of "a", "b", "count": nil or not, and the value. May end the process.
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

func probe_Foundation_NSDictionary_l4_value_forKey_at_allKeys(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", str("bee")), ("count", num(9))])
    let v = d.value(forKey: "@allKeys")
    r.record("is_nil", v == nil)
    r.record("int", int(v))
    r.record("string", v as? String)
    r.record("array_count", (v as? NSArray)?.count)
}
