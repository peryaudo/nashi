// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_locale_change_style_percent_es_ES(_ r: Recorder) {
    let f = NumberFormatter()
    f.numberStyle = .percent
    f.locale = Locale(identifier: "en_US")
    let a = f.string(from: 0.5)
    f.locale = Locale(identifier: "es_ES")
    r.record("strings", [a, f.string(from: 0.5)])
}
