// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_swiss_general(_ r: Recorder) {
    let locale = Locale(identifier: "fr_CH")
    r.record("integral", String(format: "%.7g", locale: locale, 12345.0))
    r.record("fraction", String(format: "%.10g|%g", locale: locale, -1234567.25, 1234.5))
}
