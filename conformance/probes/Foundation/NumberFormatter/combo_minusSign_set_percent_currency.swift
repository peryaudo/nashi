// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_minusSign_set_percent_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.minusSign = "neg "
    r.record("percent", f.string(from: -0.3))
    f.numberStyle = .currency
    r.record("currency", f.string(from: -3))
}
