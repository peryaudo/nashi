// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_swiss_region_override(_ r: Recorder) {
    let locale = Locale(identifier: "fr-FR-u-rg-chzzzz")
    func scalars(_ s: String) -> [String] { s.unicodeScalars.map { String($0.value, radix: 16) } }
    r.record("decimalSeparator", locale.decimalSeparator.map(scalars))
    r.record("groupingSeparator", locale.groupingSeparator.map(scalars))
    r.record("signed", scalars(String(format: "%ld|%+d", locale: locale, -9876543 as Int, 12345 as Int32)))
    r.record("unsigned", scalars(String(format: "%u|%lu", locale: locale, 4000000000 as UInt32, 9876543210 as UInt)))
    r.record("scientific", scalars(String(format: "%e|%.3E|%g", locale: locale, 1234.5, -0.000123456, 12345678.5)))
    r.record("fixed", scalars(String(format: "%.2f", locale: locale, 1234567.25)))
}
