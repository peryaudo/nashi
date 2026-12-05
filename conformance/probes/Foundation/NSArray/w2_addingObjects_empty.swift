// SPDX-License-Identifier: Apache-2.0
// W2: addingObjects(from:) with an empty array.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_w2_addingObjects_empty(_ r: Recorder) {
    r.record("result", textsOf(strs(["a", "b"]).addingObjects(from: [])))
}
