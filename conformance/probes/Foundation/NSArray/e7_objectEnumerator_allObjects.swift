// SPDX-License-Identifier: Apache-2.0
// E7: objectEnumerator(): one nextObject(), then allObjects, then nextObject(), then allObjects again.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_e7_objectEnumerator_allObjects(_ r: Recorder) {
    let e = strs(["a", "b", "c"]).objectEnumerator()
    r.record("first", e.nextObject() as? String)
    r.record("all", textsOf(e.allObjects))
    r.record("next_is_nil", e.nextObject() == nil)
    r.record("all_again_count", e.allObjects.count)
}
