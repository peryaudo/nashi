// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_locale_change_scientific_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.numberStyle = .scientific
    f.locale = Locale(identifier: "en_US")
    let a = f.string(from: 0.0345)
    f.locale = Locale(identifier: "fr_FR")
    r.record("strings", [a, f.string(from: 0.0345)])
}
