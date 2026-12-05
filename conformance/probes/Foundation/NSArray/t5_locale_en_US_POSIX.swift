// SPDX-License-Identifier: Apache-2.0
// T5: description(withLocale: Locale(identifier: 'en_US_POSIX')) on the numbers 1234.5 and 7.
import Foundation
import ProbeKit

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

/// The UTF-16 code units of a string.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSArray_t5_locale_en_US_POSIX(_ r: Recorder) {
    let a = NSArray(array: [1234.5, 7] as [Any])
    let s = a.description(withLocale: Locale(identifier: "en_US_POSIX"))
    r.record("text", s)
    r.record("units", units(s))
}
