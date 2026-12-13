// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_notANumberSymbol_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.notANumberSymbol = "n.a."
    r.record("custom", f.number(from: "n.a.")?.doubleValue.isNaN)
    r.record("default", f.number(from: "NaN")?.doubleValue.isNaN)
}
