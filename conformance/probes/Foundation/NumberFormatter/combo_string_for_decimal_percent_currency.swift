// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_string_for_decimal_percent_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    r.record("percent", f.string(for: Decimal(string: "0.125")))
    f.numberStyle = .currency
    r.record("currency", f.string(for: Decimal(string: "1234.5")))
    r.record("string", f.string(for: "12"))
}
