// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_integer_grouping_swiss(_ r: Recorder) {
    r.record("german", String(format: "%ld|%ld", locale: Locale(identifier: "de_CH"), 1234567890, -54321))
    r.record("french", String(format: "%ld|%ld", locale: Locale(identifier: "fr_CH"), 1234567890, -54321))
}
