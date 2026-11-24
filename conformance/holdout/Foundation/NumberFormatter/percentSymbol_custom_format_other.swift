// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_percentSymbol_custom_format_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.percentSymbol = " per cent"
    r.record("readBack", f.percentSymbol)
    r.record("string", f.string(from: 0.5))
}
