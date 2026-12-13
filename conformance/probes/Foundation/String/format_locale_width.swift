// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_width(_ r: Recorder) {
    r.record("german", String(format: "[%12d][%-12d][%12.2f][%-12.2f][%3d]", locale: Locale(identifier: "de_DE"),
        1234567, -1234567, 1234.5, -1234.5, 1234567))
    r.record("french", String(format: "[%12d][%-12d][%12.2f][%-12.2f][%3d]", locale: Locale(identifier: "fr_FR"),
        1234567, -1234567, 1234.5, -1234.5, 1234567))
}
