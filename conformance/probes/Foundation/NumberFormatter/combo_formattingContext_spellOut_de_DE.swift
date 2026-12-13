// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_formattingContext_spellOut_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .spellOut
    var out: [String?] = []
    for c in [Formatter.Context.beginningOfSentence, .middleOfSentence, .dynamic, .standalone] {
        f.formattingContext = c
        out.append(f.string(from: 21))
    }
    r.record("strings", out)
}
