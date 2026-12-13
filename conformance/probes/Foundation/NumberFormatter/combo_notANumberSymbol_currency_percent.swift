// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_notANumberSymbol_currency_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.notANumberSymbol = "NaN!"
    let nan = NSNumber(value: Double.nan)
    r.record("currency", f.string(from: nan))
    f.numberStyle = .percent
    r.record("percent", f.string(from: nan))
}
