// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_string_from_decimal_number_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    r.record("strings", ["12345678901234567890.126", "-0.005", "0.994"].map { f.string(from: NSDecimalNumber(string: $0)) })
}
