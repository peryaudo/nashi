// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_sign_flags(_ r: Recorder) {
    r.record("german", String(format: "[%+d][%+d][% d][% d][%+.2f][% .2f]", locale: Locale(identifier: "de_DE"),
        1234567, -1234567, 1234567, -1234567, 1234.5, 1234.5))
    r.record("french", String(format: "[%+d][%+d][% d][% d][%+.2f][% .2f]", locale: Locale(identifier: "fr_FR"),
        1234567, -1234567, 1234567, -1234567, 1234.5, 1234.5))
}
