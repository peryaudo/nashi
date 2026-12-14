// SPDX-License-Identifier: Apache-2.0
// X9: an NSArray of other strings formatted with %@, against description.
import Foundation
import ProbeKit

/// The UTF-16 code units of a string.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSArray_x9_format_strings_other(_ r: Recorder) {
    let a = NSArray(array: ["p q", "", "r"])
    let s = String(format: "%@", a)
    r.record("equals_description", s == a.description)
    r.record("text", s)
    r.record("units", units(s))
}
