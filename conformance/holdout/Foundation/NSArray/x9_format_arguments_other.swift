// SPDX-License-Identifier: Apache-2.0
// X9: another NSArray formatted with %@ through String(format:arguments:), against description.
import Foundation
import ProbeKit

/// The UTF-16 code units of a string.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSArray_x9_format_arguments_other(_ r: Recorder) {
    let a = NSArray(array: ["v w"])
    let s = String(format: "%@", arguments: [a])
    r.record("equals_description", s == a.description)
    r.record("text", s)
    r.record("units", units(s))
}
