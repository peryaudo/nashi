// SPDX-License-Identifier: Apache-2.0
// S6: keysOfEntries(passingTest:) keeping the odd values: the keys, sorted.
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

func probe_Foundation_NSDictionary_s6_keysOfEntries_filter_other(_ r: Recorder) {
    let d = native([("p", num(7)), ("q", num(8)), ("r", num(9)), ("s", num(11)), ("t", num(12))])
    let keys = d.keysOfEntries(passingTest: { _, v, _ in (int(v) ?? 0) % 2 == 1 })
    r.record("keys", keys.compactMap { $0.base as? String }.sorted())
}
