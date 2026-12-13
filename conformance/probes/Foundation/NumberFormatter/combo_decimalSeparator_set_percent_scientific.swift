// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_decimalSeparator_set_percent_scientific(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.decimalSeparator = "~"
    f.minimumFractionDigits = 1
    r.record("percent", f.string(from: 0.255))
    f.numberStyle = .scientific
    r.record("scientific", f.string(from: 12345))
}
