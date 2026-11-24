// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_nilSymbol_string_for_nil_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.nilSymbol = "n/a"
    r.record("readBack", f.nilSymbol)
    r.record("string", f.string(for: nil))
}
