// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_fraction_digits_order_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.maximumFractionDigits = 0
    r.record("max0", [f.minimumFractionDigits, f.maximumFractionDigits])
    f.minimumFractionDigits = 3
    r.record("min3", [f.minimumFractionDigits, f.maximumFractionDigits])
    r.record("string", f.string(from: 5.5))
}
