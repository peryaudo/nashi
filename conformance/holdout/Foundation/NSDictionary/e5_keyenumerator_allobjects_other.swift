// SPDX-License-Identifier: Apache-2.0
// E5: keyEnumerator() of five entries: one nextObject(), then allObjects, nextObject(), and allObjects again.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_e5_keyenumerator_allobjects_other(_ r: Recorder) {
    let d = native([("a", str("1")), ("b", str("2")), ("c", str("3")), ("d", str("4")), ("e", str("5"))])
    let e = d.keyEnumerator()
    r.record("first_nil", e.nextObject() == nil)
    r.record("rest", e.allObjects.count)
    r.record("then_nil", e.nextObject() == nil)
    r.record("rest_again", e.allObjects.count)
}
