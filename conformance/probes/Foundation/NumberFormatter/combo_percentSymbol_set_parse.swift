// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_percentSymbol_set_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.percentSymbol = "pc"
    r.record("string", f.string(from: 0.82))
    r.record("parsed", f.number(from: "82pc")?.doubleValue)
    r.record("old", f.number(from: "82%")?.doubleValue)
}
