// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_star_width(_ r: Recorder) {
    r.record("german", String(format: "[%*d][%*d][%.*f]", locale: Locale(identifier: "de_DE"),
        Int32(12), Int32(1234567), Int32(-12), Int32(1234567), Int32(3), 1234.5))
    r.record("french", String(format: "[%*d][%*d][%.*f]", locale: Locale(identifier: "fr_FR"),
        Int32(12), Int32(1234567), Int32(-12), Int32(1234567), Int32(3), 1234.5))
}
