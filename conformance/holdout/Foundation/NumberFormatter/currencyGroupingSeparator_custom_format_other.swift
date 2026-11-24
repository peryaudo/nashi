// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencyGroupingSeparator_custom_format_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.currencyGroupingSeparator = "\u{00A0}"
    r.record("readBack", f.currencyGroupingSeparator)
    r.record("string", f.string(from: 7654321))
}
