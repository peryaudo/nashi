// SPDX-License-Identifier: Apache-2.0
// T5: description(withLocale: Locale(identifier: "en_US_POSIX")) on a set of the one number 1234.5: the text, and whether it equals description.
import Foundation
import ProbeKit

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_t5_locale_en_us_posix(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 1234.5)])
    let d = s.description(withLocale: Locale(identifier: "en_US_POSIX"))
    r.record("text", d)
    r.record("units", units(d))
    r.record("equals_description", d == s.description)
}
