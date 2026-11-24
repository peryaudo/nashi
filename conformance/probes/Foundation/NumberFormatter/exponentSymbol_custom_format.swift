// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_exponentSymbol_custom_format(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .scientific
    f.exponentSymbol = "x10^"
    r.record("readBack", f.exponentSymbol)
    r.record("string", f.string(from: 12345))
}
