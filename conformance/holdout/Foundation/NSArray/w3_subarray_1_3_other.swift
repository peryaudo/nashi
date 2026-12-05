// SPDX-License-Identifier: Apache-2.0
// W3: subarray(with: (2, 2)) on the strings p to t.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_w3_subarray_1_3_other(_ r: Recorder) {
    r.record("result", textsOf(strs(["p", "q", "r", "s", "t"]).subarray(with: NSRange(location: 2, length: 2))))
}
