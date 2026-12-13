// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_alternate_form(_ r: Recorder) {
    r.record("german", String(format: "[%#.0f][%#.0e][%#g][%#x][%#o]", locale: Locale(identifier: "de_DE"),
        1234.0, 5.0, 1234.0, Int32(255), Int32(8)))
    r.record("french", String(format: "[%#.0f][%#.0e][%#g][%#x][%#o]", locale: Locale(identifier: "fr_FR"),
        1234.0, 5.0, 1234.0, Int32(255), Int32(8)))
}
