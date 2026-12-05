// SPDX-License-Identifier: Apache-2.0
// S11: sortedArray(using: #selector(NSString.compare(_:))) on b, A, a, B.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_s11_selector_string_compare(_ r: Recorder) {
    r.record("sorted", textsOf(strs(["b", "A", "a", "B"]).sortedArray(using: #selector(NSString.compare(_:)))))
}
