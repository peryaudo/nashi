// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_exponentSymbol_set_fr_FR_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .scientific
    f.exponentSymbol = "x10^"
    r.record("string", f.string(from: 4500))
    r.record("parsed", f.number(from: "4,5x10^3")?.doubleValue)
}
