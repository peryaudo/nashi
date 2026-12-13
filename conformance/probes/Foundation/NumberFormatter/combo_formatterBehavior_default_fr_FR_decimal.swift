// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_formatterBehavior_default_fr_FR_decimal(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.formatterBehavior = .default
    f.numberStyle = .decimal
    r.record("string", f.string(from: 1234.5))
    f.formatterBehavior = .behavior10_4
    r.record("string104", f.string(from: 1234.5))
}
