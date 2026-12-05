// SPDX-License-Identifier: Apache-2.0
// T6: description(withLocale: nil, indent: 1) on an array holding p and an array of q: the text as code units.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

/// The UTF-16 code units of a string.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSArray_t6_indent_1_nested_other(_ r: Recorder) {
    let s = NSArray(array: ["p", strs(["q"])]).description(withLocale: nil, indent: 1)
    r.record("text", s)
    r.record("units", units(s))
}
