// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_locale_set_get_de_CH_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_CH")
    f.numberStyle = .percent
    r.record("identifier", f.locale.identifier)
    r.record("string", f.string(from: 1234.567))
}
