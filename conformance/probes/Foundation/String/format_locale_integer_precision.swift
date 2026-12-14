// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_integer_precision(_ r: Recorder) {
    r.record("german", String(format: "[%.3d][%12.6d][%012.6d][%.0d][%.9d][%+.6d]", locale: Locale(identifier: "de_DE"),
        7, 1234, -1234, 0, 1234567, 42))
    r.record("french", String(format: "[%.3d][%12.6d][%012.6d][%.0d][%.9d][%+.6d]", locale: Locale(identifier: "fr_FR"),
        7, 1234, -1234, 0, 1234567, 42))
}
