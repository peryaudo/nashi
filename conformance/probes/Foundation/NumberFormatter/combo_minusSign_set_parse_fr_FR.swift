// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_minusSign_set_parse_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .decimal
    f.minusSign = "~"
    r.record("string", f.string(from: -4.5))
    r.record("parsed", f.number(from: "~4,5")?.doubleValue)
}
