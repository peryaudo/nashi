// SPDX-License-Identifier: Apache-2.0
// T5: description(withLocale: Locale(identifier: "fr_FR")) on a set of the one number 9876.25: the text.
import Foundation
import ProbeKit

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

func probe_Foundation_NSSet_t5_locale_de_de_other(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 9876.25)])
    let d = s.description(withLocale: Locale(identifier: "fr_FR"))
    r.record("text", d)
    r.record("units", units(d))
    r.record("equals_description", d == s.description)
}
