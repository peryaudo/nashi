// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencySymbol_custom_round_trip(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.currencySymbol = "Fr."
    let text = f.string(from: 1234.5)
    r.record("string", text)
    r.record("number", text.flatMap { f.number(from: $0) }?.doubleValue)
}
