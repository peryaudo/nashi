// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_currencyGroupingSeparator_set_de_DE_isocode(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .currencyISOCode
    f.currencyGroupingSeparator = "_"
    r.record("string", f.string(from: 1234567.5))
}
