// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_percentSymbol_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.percentSymbol = "pct"
    f.percentSymbol = nil
    r.record("readBack", f.percentSymbol)
    r.record("string", f.string(from: 0.25))
}
