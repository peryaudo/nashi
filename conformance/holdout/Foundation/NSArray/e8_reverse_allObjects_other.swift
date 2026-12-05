// SPDX-License-Identifier: Apache-2.0
// E8: reverseObjectEnumerator() on p, q, r, s: one nextObject(), then allObjects.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_e8_reverse_allObjects_other(_ r: Recorder) {
    let e = strs(["p", "q", "r", "s"]).reverseObjectEnumerator()
    r.record("first", e.nextObject() as? String)
    r.record("all", textsOf(e.allObjects))
}
