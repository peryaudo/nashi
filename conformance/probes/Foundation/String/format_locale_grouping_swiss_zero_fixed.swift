// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_swiss_zero_fixed(_ r: Recorder) {
    let locale = Locale(identifier: "fr_CH")
    r.record("positive", String(format: "[%012.2f]", locale: locale, 12345.0))
    r.record("negative", String(format: "[%014.1f]", locale: locale, -1234567.5))
}
