// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_exponent_general(_ r: Recorder) {
    let de = Locale(identifier: "de_DE")
    r.record("e", String(format: "%e", locale: de, 1234.5))
    r.record("ePrecision", String(format: "%.2e", locale: de, 0.000123))
    r.record("eUpper", String(format: "%E", locale: de, 1234.5))
    r.record("g", String(format: "%g", locale: de, 1234.5))
    r.record("gLarge", String(format: "%g", locale: de, 12345678.5))
    r.record("gSmall", String(format: "%g", locale: de, 0.0000123))
    r.record("gPrecision", String(format: "%.3g", locale: de, 1234.5))
    r.record("gUpper", String(format: "%G", locale: de, 0.0000123))
    r.record("english", String(format: "%e|%g", locale: Locale(identifier: "en_US"), 1234.5, 1234.5))
}
