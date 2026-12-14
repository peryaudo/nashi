// SPDX-License-Identifier: Apache-2.0
// X9: an NSMutableArray of one string formatted with %@, against description.
import Foundation
import ProbeKit

/// The UTF-16 code units of a string.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSArray_x9_format_mutable_one(_ r: Recorder) {
    let a = NSMutableArray(array: ["a"])
    let s = String(format: "%@", a)
    r.record("equals_description", s == a.description)
    r.record("text", s)
    r.record("units", units(s))
}
