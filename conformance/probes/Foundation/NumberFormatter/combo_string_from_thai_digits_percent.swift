// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_string_from_thai_digits_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "th_TH@numbers=thai")
    f.numberStyle = .percent
    r.record("percent", f.string(from: 0.375))
    f.numberStyle = .currency
    r.record("currency", f.string(from: 1234.5))
}
