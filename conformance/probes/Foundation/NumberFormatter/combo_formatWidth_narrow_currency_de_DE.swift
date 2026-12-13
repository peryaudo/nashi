// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_formatWidth_narrow_currency_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .currency
    f.paddingCharacter = "-"
    f.formatWidth = 3
    r.record("string", f.string(from: 4321.5))
}
