// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_flags_mixed(_ r: Recorder) {
    let fr = Locale(identifier: "fr_FR")
    r.record("row", String(format: "[%8.2f][%-6d][%05d][%e][%g]", locale: fr, 3.14159, 7, 7, 0.5, 0.5))
    r.record("leftFloat", String(format: "[%-9.1f]", locale: fr, 2.25))
    r.record("zeroFloat", String(format: "[%09.2f]", locale: fr, -2.25))
    r.record("noLocale", String(format: "[%8.2f][%-6d][%05d]", locale: nil, 3.14159, 7, 7))
}
