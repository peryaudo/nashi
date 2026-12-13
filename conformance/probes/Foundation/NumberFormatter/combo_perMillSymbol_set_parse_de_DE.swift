// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_perMillSymbol_set_parse_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    f.positiveFormat = "#0\u{2030}"
    f.perMillSymbol = "pm"
    r.record("string", f.string(from: 0.25))
    r.record("parsed", f.number(from: "250pm")?.doubleValue)
}
