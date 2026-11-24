// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_integer_grouping(_ r: Recorder) {
    r.record("noLocale", String(format: "%d", locale: nil, 1234567))
    r.record("english", String(format: "%d", locale: Locale(identifier: "en_US"), 1234567))
    r.record("german", String(format: "%d", locale: Locale(identifier: "de_DE"), 1234567))
}
