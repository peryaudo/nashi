// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_percentSymbol_fr_FR_style_none(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .percent
    f.percentSymbol = "pct"
    r.record("string", f.string(from: 0.3))
    f.numberStyle = .decimal
    r.record("symbol", f.percentSymbol)
}
