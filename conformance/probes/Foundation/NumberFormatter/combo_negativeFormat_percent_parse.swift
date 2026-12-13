// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_negativeFormat_percent_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.negativeFormat = "~#,##0%"
    r.record("string", f.string(from: -0.25))
    r.record("tilde", f.number(from: "~25%")?.doubleValue)
    r.record("minus", f.number(from: "-25%")?.doubleValue)
}
