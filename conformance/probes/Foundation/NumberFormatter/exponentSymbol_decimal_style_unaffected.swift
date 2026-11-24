// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_exponentSymbol_decimal_style_unaffected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.exponentSymbol = "x10^"
    r.record("string", f.string(from: 1e20))
}
