// SPDX-License-Identifier: Apache-2.0
// S4: keysSortedByValue(using:) with the selector compare(_:) of the values' class: the keys in order.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_s4_selector_strings(_ r: Recorder) {
    let d = native([("a", str("pear")), ("b", str("apple")), ("c", str("fig"))])
    let keys = d.keysSortedByValue(using: #selector(NSString.compare(_:) as (NSString) -> (String) -> ComparisonResult))
    r.record("keys", keys.map { ($0 as? String) ?? "?" })
}
