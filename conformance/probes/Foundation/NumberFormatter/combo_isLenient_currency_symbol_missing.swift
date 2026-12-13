// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_isLenient_currency_symbol_missing(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    for lenient in [true, false] {
        f.isLenient = lenient
        r.record("lenient_\(lenient)", [f.number(from: "15.5")?.doubleValue, f.number(from: "15.5$")?.doubleValue, f.number(from: "$ 15.5")?.doubleValue])
    }
}
