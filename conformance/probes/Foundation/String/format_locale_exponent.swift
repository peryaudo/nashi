// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_exponent(_ r: Recorder) {
    r.record("german", String(format: "[%e][%E][%.2e][%+014.3e][%-14.1E][%e]", locale: Locale(identifier: "de_DE"),
        1234.5678, -0.00001234, 1.0e100, 1234.5678, 5.0, 0.0))
    r.record("french", String(format: "[%e][%E][%.2e][%+014.3e][%-14.1E][%e]", locale: Locale(identifier: "fr_FR"),
        1234.5678, -0.00001234, 1.0e100, 1234.5678, 5.0, 0.0))
}
