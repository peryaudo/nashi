// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_negative_values(_ r: Recorder) {
    r.record("german", String(format: "[%d][%ld][%.2f][%.1f]", locale: Locale(identifier: "de_DE"),
        -1234567, -9876543210, -1234.5, -0.04))
    r.record("french", String(format: "[%d][%ld][%.2f][%.1f]", locale: Locale(identifier: "fr_FR"),
        -1234567, -9876543210, -1234.5, -0.04))
}
