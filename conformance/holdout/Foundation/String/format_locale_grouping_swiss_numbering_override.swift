// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_swiss_numbering_override(_ r: Recorder) {
    let locale = Locale(identifier: "fr_CH@numbers=arab")
    r.record("integer", String(format: "%ld", locale: locale, -4005006))
}
