// SPDX-License-Identifier: Apache-2.0
// K10: #selector(NSString.caseInsensitiveCompare(_:)) accepted by sortedArray(using:): the result.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_k10_selector_caseInsensitive(_ r: Recorder) {
    let a = strs(["c", "B", "a"])
    r.record("sorted", textsOf(a.sortedArray(using: #selector(NSString.caseInsensitiveCompare(_:)))))
}
