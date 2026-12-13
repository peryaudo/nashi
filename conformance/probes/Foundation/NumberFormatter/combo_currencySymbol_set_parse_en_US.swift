// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_currencySymbol_set_parse_en_US(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.currencySymbol = "Rs"
    r.record("string", f.string(from: -12.5))
    r.record("parsed", f.number(from: "Rs12.50")?.doubleValue)
    r.record("oldSymbol", f.number(from: "$12.50")?.doubleValue)
}
