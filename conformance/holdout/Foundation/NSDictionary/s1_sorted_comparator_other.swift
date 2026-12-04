// SPDX-License-Identifier: Apache-2.0
// S1: keysSortedByValue(comparator:) comparing intValue ascending: the keys in order.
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

func probe_Foundation_NSDictionary_s1_sorted_comparator_other(_ r: Recorder) {
    let d = native([("w", num(40)), ("x", num(-5)), ("y", num(17)), ("z", num(0))])
    let keys = d.keysSortedByValue(comparator: { a, b in (int(a) ?? 0) < (int(b) ?? 0) ? .orderedAscending : ((int(a) ?? 0) > (int(b) ?? 0) ? .orderedDescending : .orderedSame) })
    r.record("keys", keys.map { ($0 as? String) ?? "?" })
}
