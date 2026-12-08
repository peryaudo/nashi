// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_width_flags(_ r: Recorder) {
    let de = Locale(identifier: "de_DE")
    r.record("width", String(format: "[%8.2f]", locale: de, 1234.5))
    r.record("leftInt", String(format: "[%-6d]", locale: de, 42))
    r.record("zeroInt", String(format: "[%05d]", locale: de, 42))
    r.record("zeroNegative", String(format: "[%06d]", locale: de, -42))
    r.record("plus", String(format: "[%+d]", locale: de, 42))
    r.record("plusFloat", String(format: "[%+.1f]", locale: de, 2.5))
    r.record("widthGrouped", String(format: "[%10d]", locale: de, 1234567))
    r.record("zeroGrouped", String(format: "[%010d]", locale: de, 1234567))
}
