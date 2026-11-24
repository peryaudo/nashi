// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_nilSymbol_empty(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.nilSymbol = "none"
    f.nilSymbol = ""
    r.record("readBack", f.nilSymbol)
    r.record("string", f.string(for: nil))
}
