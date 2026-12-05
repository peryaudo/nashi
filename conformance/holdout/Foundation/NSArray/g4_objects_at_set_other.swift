// SPDX-License-Identifier: Apache-2.0
// G4: objects(at:) on the strings p to t with the set {1, 3}.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_g4_objects_at_set_other(_ r: Recorder) {
    let a = strs(["p", "q", "r", "s", "t"])
    r.record("values", textsOf(a.objects(at: IndexSet([1, 3]))))
}
