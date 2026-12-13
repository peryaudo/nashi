// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_grouping_regions_variant(_ r: Recorder) {
    r.record("spanish", String(format: "%ld", locale: Locale(identifier: "es_ES"), 1234567))
    r.record("austrian", String(format: "%ld", locale: Locale(identifier: "de_AT"), 1234567))
    r.record("portuguese", String(format: "%.2f", locale: Locale(identifier: "pt_BR"), 1234.5))
    r.record("russian", String(format: "%.1f", locale: Locale(identifier: "ru_RU"), 0.5))
    r.record("enUS", String(format: "%ld", locale: Locale(identifier: "en_US"), 1234567))
}
