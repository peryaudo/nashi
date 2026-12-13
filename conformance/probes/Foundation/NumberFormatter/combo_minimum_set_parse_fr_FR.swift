// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_minimum_set_parse_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .decimal
    f.minimum = 1.5
    r.record("inside", f.number(from: "1,6")?.doubleValue)
    r.record("outside", f.number(from: "1,4")?.doubleValue)
    r.record("boundary", f.number(from: "1,5")?.doubleValue)
}
