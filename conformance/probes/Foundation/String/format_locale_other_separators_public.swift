// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_other_separators_public(_ r: Recorder) {
    r.record("swedish_float", String(format: "%.2f", locale: Locale(identifier: "sv_SE"), 1234.5))
    r.record("spanish_float", String(format: "%.3f", locale: Locale(identifier: "es_ES"), 0.5))
    r.record("austrian_integer", String(format: "%ld", locale: Locale(identifier: "de_AT"), 9876543))
    r.record("indian_integer", String(format: "%ld", locale: Locale(identifier: "en_IN"), 9876543))
}
