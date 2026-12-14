// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_integer_precision_and_width(_ r: Recorder) {
    let de = Locale(identifier: "de_DE")
    r.record("precision", String(format: "[%.5d]", locale: de, 42))
    r.record("precisionWidth", String(format: "[%8.5d]", locale: de, 42))
    r.record("precisionNegative", String(format: "[%.4d]", locale: de, -7))
    r.record("precisionGrouped", String(format: "[%.6d]", locale: de, 1234))
}
