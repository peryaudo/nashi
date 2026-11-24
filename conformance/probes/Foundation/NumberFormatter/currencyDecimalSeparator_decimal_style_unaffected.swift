// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencyDecimalSeparator_decimal_style_unaffected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.currencyDecimalSeparator = ";"
    r.record("decimalSeparator", f.decimalSeparator)
    r.record("string", f.string(from: 1234.5))
}
