// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_positiveFormat_digits_then_set(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .decimal
    f.minimumFractionDigits = 4
    f.positiveFormat = "0.#"
    r.record("digits", [f.minimumFractionDigits, f.maximumFractionDigits, f.minimumIntegerDigits])
    r.record("string", f.string(from: 2.55))
}
