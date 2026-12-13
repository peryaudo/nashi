// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_general(_ r: Recorder) {
    r.record("german", String(format: "[%g][%g][%g][%G][%.3g][%.10g][%+010g]", locale: Locale(identifier: "de_DE"),
        1234.5678, 123456.0, 1234567.0, 0.00001234, 1234567.0, 1234567.5, 12.5))
    r.record("french", String(format: "[%g][%g][%g][%G][%.3g][%.10g][%+010g]", locale: Locale(identifier: "fr_FR"),
        1234.5678, 123456.0, 1234567.0, 0.00001234, 1234567.0, 1234567.5, 12.5))
}
