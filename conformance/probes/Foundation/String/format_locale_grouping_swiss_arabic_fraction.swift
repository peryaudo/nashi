// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_swiss_arabic_fraction(_ r: Recorder) {
    let locale = Locale(identifier: "fr-CH-u-nu-arab")
    r.record("fixed", String(format: "%.2f|%f", locale: locale, 1234567.25, -0.5))
    r.record("padded", String(format: "[%012.2f]", locale: locale, 12345.5))
    r.record("scientific", String(format: "%e", locale: locale, 1234.5))
}
