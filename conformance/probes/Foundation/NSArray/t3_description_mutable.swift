// SPDX-License-Identifier: Apache-2.0
// T3: description of an NSMutableArray of a, b: whether it equals that of the immutable one, and the text.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

/// The UTF-16 code units of a string.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

/// Whether an element is the very object given.
private func same(_ x: Any?, _ y: AnyObject) -> Bool { (x as AnyObject?) === y }

func probe_Foundation_NSArray_t3_description_mutable(_ r: Recorder) {
    let s = mstrs(["a", "b"]).description
    r.record("same", s == strs(["a", "b"]).description)
    r.record("text", s)
    r.record("units", units(s))
}
