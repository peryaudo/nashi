// SPDX-License-Identifier: Apache-2.0
// L6: allKeys(for: 5 on other entries): the keys, sorted.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_l6_allKeys_for_one_other(_ r: Recorder) {
    let d = native([("p", num(5)), ("q", num(6)), ("r", num(5)), ("s", num(5))])
    let keys = d.allKeys(for: num(5))
    r.record("keys", keys.compactMap { $0 as? String }.sorted())
}
