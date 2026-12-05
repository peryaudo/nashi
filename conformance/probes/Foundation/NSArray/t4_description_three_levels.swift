// SPDX-License-Identifier: Apache-2.0
// T4: description of three levels of arrays.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

/// The UTF-16 code units of a string.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSArray_t4_description_three_levels(_ r: Recorder) {
    let s = NSArray(array: [NSArray(array: [strs(["a"])])]).description
    r.record("text", s)
    r.record("units", units(s))
}
