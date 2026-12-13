// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_positiveFormat_percent_currency_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "ja_JP")
    f.numberStyle = .currency
    f.positiveFormat = "#,##0.0 \u{00A4}\u{00A4}"
    r.record("string", f.string(from: 1234.56))
    r.record("code", f.currencyCode)
}
