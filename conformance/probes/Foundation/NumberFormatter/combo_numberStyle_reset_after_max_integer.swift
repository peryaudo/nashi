// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_numberStyle_reset_after_max_integer(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumIntegerDigits = 2
    f.numberStyle = .currency
    r.record("digits", [f.minimumIntegerDigits, f.maximumIntegerDigits, f.minimumFractionDigits, f.maximumFractionDigits])
    r.record("string", f.string(from: 12345.678))
}
