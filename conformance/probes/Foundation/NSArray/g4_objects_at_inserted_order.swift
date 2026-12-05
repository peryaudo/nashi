// SPDX-License-Identifier: Apache-2.0
// G4: objects(at:) with a set built by inserting 4 and then 0: the order answered.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_g4_objects_at_inserted_order(_ r: Recorder) {
    let a = strs(["a", "b", "c", "d", "e"])
    var s = IndexSet()
    s.insert(4)
    s.insert(0)
    r.record("values", textsOf(a.objects(at: s)))
}
