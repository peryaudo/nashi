// SPDX-License-Identifier: Apache-2.0
// E6: objectEnumerator(): nextObject() until nil, the objects sorted, then nil again.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_e6_objectenumerator_exhaust(_ r: Recorder) {
    let d = native([("a", str("x")), ("b", str("y")), ("c", str("z"))])
    let e = d.objectEnumerator()
    var got: [String] = []
    while let x = e.nextObject() { got.append((x as? String) ?? "?") }
    r.record("objects", got.sorted())
    r.record("again_nil", e.nextObject() == nil)
    r.record("third_nil", e.nextObject() == nil)
}
