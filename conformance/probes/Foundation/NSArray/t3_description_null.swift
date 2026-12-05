// SPDX-License-Identifier: Apache-2.0
// T3: description of an array holding NSNull().
import Foundation
import ProbeKit

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

/// The UTF-16 code units of a string.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSArray_t3_description_null(_ r: Recorder) {
    let s = NSArray(array: [NSNull()]).description
    r.record("text", s)
    r.record("units", units(s))
}
