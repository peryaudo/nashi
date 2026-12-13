// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_usesGroupingSeparator_false_percent_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .percent
    f.usesGroupingSeparator = false
    r.record("string", f.string(from: 123.45))
    f.usesGroupingSeparator = true
    r.record("again", f.string(from: 123.45))
}
