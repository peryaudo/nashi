// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_numberStyle_digits_set_after_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.maximumFractionDigits = 3
    f.numberStyle = .decimal
    r.record("max", f.maximumFractionDigits)
    r.record("string", f.string(from: 0.123456))
    f.numberStyle = .percent
    r.record("percent", f.string(from: 0.123456))
}
