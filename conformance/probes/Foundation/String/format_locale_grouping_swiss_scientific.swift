// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_swiss_scientific(_ r: Recorder) {
    let locale = Locale(identifier: "fr_CH")
    r.record("e", String(format: "%e", locale: locale, 1234.5))
    r.record("eUpper", String(format: "%.3E", locale: locale, -0.000123456))
    r.record("gLarge", String(format: "%g", locale: locale, 12345678.5))
    r.record("gSmall", String(format: "%g", locale: locale, 0.0000125))
}
