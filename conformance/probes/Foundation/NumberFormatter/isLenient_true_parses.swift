// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_isLenient_true_parses(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.isLenient = true
    r.record("readBack", f.isLenient)
    r.record("withoutSymbol", f.number(from: "1,234.50")?.doubleValue)
    r.record("spaced", f.number(from: "$ 1,234.50")?.doubleValue)
    r.record("trailingLetters", f.number(from: "$12abc")?.doubleValue)
}
