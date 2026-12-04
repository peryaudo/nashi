// SPDX-License-Identifier: Apache-2.0
// S4: keysSortedByValue(using:) with the selector compare(_:) of the values' class: the keys in order.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_s4_selector_numbers(_ r: Recorder) {
    let d = native([("a", num(3)), ("b", num(1)), ("c", num(2))])
    let keys = d.keysSortedByValue(using: #selector(NSNumber.compare(_:)))
    r.record("keys", keys.map { ($0 as? String) ?? "?" })
}
