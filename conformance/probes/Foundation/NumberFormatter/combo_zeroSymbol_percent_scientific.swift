// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_zeroSymbol_percent_scientific(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.zeroSymbol = "none"
    f.numberStyle = .percent
    r.record("percent", f.string(from: 0))
    f.numberStyle = .scientific
    r.record("scientific", f.string(from: -0.0))
}
