// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_locale_set_before_style_de_CH_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_CH")
    f.numberStyle = .currency
    r.record("code", f.currencyCode)
    r.record("string", f.string(from: 1234.5))
    f.locale = Locale(identifier: "de_CH")
    r.record("again", f.string(from: 1234.5))
}
