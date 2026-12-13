// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_number_from_de_DE_negative_grouped(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    r.record("grouped", f.number(from: "-1.234.567,5")?.doubleValue)
    r.record("english", f.number(from: "1,234.5")?.doubleValue)
    r.record("exponent", f.number(from: "2,5E3")?.doubleValue)
}
