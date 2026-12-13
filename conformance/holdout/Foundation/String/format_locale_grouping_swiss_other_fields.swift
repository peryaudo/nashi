// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_swiss_other_fields(_ r: Recorder) {
    let locale = Locale(identifier: "fr_CH")
    r.record("unsigned", String(format: "%lu", locale: locale, 7654321 as UInt))
    r.record("fixed", String(format: "[%015.3f]", locale: locale, 98765.125))
    r.record("general", String(format: "%.9g", locale: locale, 7654321.5))
}
