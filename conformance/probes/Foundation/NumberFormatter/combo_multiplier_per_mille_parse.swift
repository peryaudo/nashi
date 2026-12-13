// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_multiplier_per_mille_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "#0.#\u{2030}"
    r.record("multiplier", f.multiplier?.doubleValue)
    r.record("string", f.string(from: 0.1234))
    r.record("parsed", f.number(from: "250\u{2030}")?.doubleValue)
}
