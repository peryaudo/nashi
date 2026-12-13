// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_numberStyle_back_to_none_from_percent_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .percent
    f.numberStyle = .none
    r.record("string", f.string(from: 12345.678))
    r.record("grouping", f.usesGroupingSeparator)
    r.record("maxFraction", f.maximumFractionDigits)
}
