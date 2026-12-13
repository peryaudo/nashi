// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_swiss_fraction_other(_ r: Recorder) {
    let locale = Locale(identifier: "fr_CH@numbers=arab")
    r.record("fixed", String(format: "%.3f", locale: locale, -9876543.125))
    r.record("scientific", String(format: "%.4e", locale: locale, 98765.5))
    r.record("latinScientific", String(format: "%.4e", locale: Locale(identifier: "fr_CH"), 98765.5))
}
