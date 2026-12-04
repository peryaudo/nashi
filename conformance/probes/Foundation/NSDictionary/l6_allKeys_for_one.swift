// SPDX-License-Identifier: Apache-2.0
// L6: allKeys(for: 1): the keys, sorted.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_l6_allKeys_for_one(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(1)), ("c", num(2))])
    let keys = d.allKeys(for: num(1))
    r.record("keys", keys.compactMap { $0 as? String }.sorted())
}
