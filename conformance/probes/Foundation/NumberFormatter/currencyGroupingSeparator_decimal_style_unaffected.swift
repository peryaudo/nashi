// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencyGroupingSeparator_decimal_style_unaffected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.currencyGroupingSeparator = "'"
    r.record("groupingSeparator", f.groupingSeparator)
    r.record("string", f.string(from: 1234567.5))
}
