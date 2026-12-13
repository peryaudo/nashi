// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_float_precision(_ r: Recorder) {
    r.record("german", String(format: "[%f][%.0f][%.0f][%.2f][%.10f]", locale: Locale(identifier: "de_DE"),
        1234567.25, 2.5, 1234567.5, 0.125, 1.0 / 3.0))
    r.record("french", String(format: "[%f][%.0f][%.0f][%.2f][%.10f]", locale: Locale(identifier: "fr_FR"),
        1234567.25, 2.5, 1234567.5, 0.125, 1.0 / 3.0))
}
