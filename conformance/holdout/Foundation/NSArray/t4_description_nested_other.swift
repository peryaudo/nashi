// SPDX-License-Identifier: Apache-2.0
// T4: description of an array holding a string and an array of three strings.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

/// The UTF-16 code units of a string.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSArray_t4_description_nested_other(_ r: Recorder) {
    let s = NSArray(array: ["p", strs(["q", "r", "s"])]).description
    r.record("text", s)
    r.record("units", units(s))
}
