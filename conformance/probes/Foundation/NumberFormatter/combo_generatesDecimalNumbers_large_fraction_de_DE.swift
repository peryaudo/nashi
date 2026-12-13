// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_generatesDecimalNumbers_large_fraction_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    f.generatesDecimalNumbers = true
    let n = f.number(from: "1.234.567.890.123.456.789,125")
    r.record("isDecimal", n is NSDecimalNumber)
    r.record("text", n?.stringValue)
}
