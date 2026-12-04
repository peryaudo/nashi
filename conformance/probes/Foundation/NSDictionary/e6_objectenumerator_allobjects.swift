// SPDX-License-Identifier: Apache-2.0
// E6: objectEnumerator(): one nextObject(), then allObjects, nextObject(), and allObjects again.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_e6_objectenumerator_allobjects(_ r: Recorder) {
    let d = native([("a", str("x")), ("b", str("y")), ("c", str("z"))])
    let e = d.objectEnumerator()
    r.record("first_nil", e.nextObject() == nil)
    r.record("rest", e.allObjects.count)
    r.record("then_nil", e.nextObject() == nil)
    r.record("rest_again", e.allObjects.count)
}
