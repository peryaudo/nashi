// SPDX-License-Identifier: Apache-2.0
// W3: subarray(with: (1, 3)) on the strings a to e.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_w3_subarray_1_3(_ r: Recorder) {
    r.record("result", textsOf(strs(["a", "b", "c", "d", "e"]).subarray(with: NSRange(location: 1, length: 3))))
}
