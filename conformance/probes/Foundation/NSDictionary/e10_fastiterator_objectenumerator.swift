// SPDX-License-Identifier: Apache-2.0
// E10: NSFastEnumerationIterator of the dictionary's objectEnumerator(): its elements, sorted.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_e10_fastiterator_objectenumerator(_ r: Recorder) {
    let d = native([("a", str("x")), ("b", str("y")), ("c", str("z"))])
    var it = NSFastEnumerationIterator(d.objectEnumerator())
    var got: [String] = []
    while let x = it.next() { got.append((x as? String) ?? "?") }
    r.record("elements", got.sorted())
}
