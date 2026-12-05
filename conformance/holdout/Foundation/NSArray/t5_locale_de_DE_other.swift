// SPDX-License-Identifier: Apache-2.0
// T5: description(withLocale: de_DE) on the numbers 0.25 and 98765.
import Foundation
import ProbeKit

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

/// The UTF-16 code units of a string.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSArray_t5_locale_de_DE_other(_ r: Recorder) {
    let a = NSArray(array: [0.25, 98765] as [Any])
    let s = a.description(withLocale: Locale(identifier: "de_DE"))
    r.record("text", s)
    r.record("units", units(s))
}
