// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_integer_grouping_other(_ r: Recorder) {
    r.record("french", String(format: "%ld", locale: Locale(identifier: "fr_FR"), 9876543))
    r.record("swiss", String(format: "%ld", locale: Locale(identifier: "de_CH"), 9876543))
}
