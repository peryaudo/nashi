// SPDX-License-Identifier: Apache-2.0
// E10: for x in d.keyEnumerator(): the elements, sorted.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_e10_forin_keyenumerator(_ r: Recorder) {
    let d = native([("a", str("x")), ("b", str("y")), ("c", str("z"))])
    var got: [String] = []
    for x in d.keyEnumerator() { got.append((x as? String) ?? "?") }
    r.record("elements", got.sorted())
}
