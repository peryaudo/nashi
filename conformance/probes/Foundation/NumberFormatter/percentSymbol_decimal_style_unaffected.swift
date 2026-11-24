// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_percentSymbol_decimal_style_unaffected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.percentSymbol = "pct"
    r.record("string", f.string(from: 0.25))
    r.record("number", f.number(from: "25pct")?.doubleValue)
}
