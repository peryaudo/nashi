// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_perMillSymbol_custom_format_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "#0\u{2030}"
    f.perMillSymbol = "/1000"
    r.record("readBack", f.perMillSymbol)
    r.record("string", f.string(from: 0.5))
}
