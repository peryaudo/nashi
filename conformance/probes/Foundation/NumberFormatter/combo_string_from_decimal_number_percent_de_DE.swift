// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_string_from_decimal_number_percent_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .percent
    f.maximumFractionDigits = 12
    r.record("string", f.string(from: NSDecimalNumber(string: "0.123456789012345")))
}
