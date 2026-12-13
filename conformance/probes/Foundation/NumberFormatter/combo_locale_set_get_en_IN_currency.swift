// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_locale_set_get_en_IN_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_IN")
    f.numberStyle = .currency
    r.record("string", f.string(from: 12345678.5))
    r.record("parsed", f.number(from: "\u{20B9}1,23,45,678.50")?.doubleValue)
}
