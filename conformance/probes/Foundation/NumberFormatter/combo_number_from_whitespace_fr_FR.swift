// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_number_from_whitespace_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .decimal
    r.record("trailing", f.number(from: "17 ")?.doubleValue)
    r.record("leading", f.number(from: " 17")?.doubleValue)
    r.record("nnbsp", f.number(from: "1\u{202F}700")?.doubleValue)
    r.record("nbsp", f.number(from: "1\u{00A0}700")?.doubleValue)
}
