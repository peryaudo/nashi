// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencyDecimalSeparator_custom_format_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.currencyDecimalSeparator = ","
    r.record("readBack", f.currencyDecimalSeparator)
    r.record("string", f.string(from: 0.75))
}
