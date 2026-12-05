// SPDX-License-Identifier: Apache-2.0
// S11: sortedArray(using: #selector(NSString.caseInsensitiveCompare(_:))) on b, A, a, B: the lower-cased texts, and whether equal neighbors kept their order.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of a Swift array of Any, each as a Swift string or nil.
private func textsOf(_ a: [Any]) -> [String?] { a.map { $0 as? String } }

func probe_Foundation_NSArray_s11_selector_case_insensitive(_ r: Recorder) {
    let s = textsOf(strs(["b", "A", "a", "B"]).sortedArray(using: #selector(NSString.caseInsensitiveCompare(_:)))).map { $0 ?? "" }
    r.record("lowered", s.map { $0.lowercased() })
    r.record("kept_order", s == ["A", "a", "b", "B"])
}
