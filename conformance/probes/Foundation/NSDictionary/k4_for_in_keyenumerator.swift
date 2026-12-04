// SPDX-License-Identifier: Apache-2.0
// K4: whether for x in d.keyEnumerator() builds with x of type Any; the keys, sorted.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_k4_for_in_keyenumerator(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(2))])
    var seen: [String] = []
    for x in d.keyEnumerator() {
        let element: Any = x
        seen.append((element as? String) ?? "?")
    }
    r.record("keys", seen.sorted())
}
