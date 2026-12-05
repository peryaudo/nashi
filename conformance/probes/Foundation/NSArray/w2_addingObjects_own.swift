// SPDX-License-Identifier: Apache-2.0
// W2: addingObjects(from:) with the receiver's own contents.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_w2_addingObjects_own(_ r: Recorder) {
    let a = strs(["a", "b"])
    r.record("result", textsOf(a.addingObjects(from: a as! [Any])))
}
