// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_decimal_separator(_ r: Recorder) {
    r.record("posix", String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), 1234.5))
    r.record("german", String(format: "%.2f", locale: Locale(identifier: "de_DE"), 1234.5))
    r.record("french", String(format: "%.2f", locale: Locale(identifier: "fr_FR"), 1234.5))
}
