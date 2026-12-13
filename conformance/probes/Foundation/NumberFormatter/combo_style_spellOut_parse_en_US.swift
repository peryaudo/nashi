// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_spellOut_parse_en_US(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .spellOut
    r.record("word", f.number(from: "forty-two")?.doubleValue)
    r.record("digits", f.number(from: "42")?.doubleValue)
}
