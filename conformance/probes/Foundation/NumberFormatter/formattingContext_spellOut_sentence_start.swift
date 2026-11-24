// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formattingContext_spellOut_sentence_start(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .spellOut
    f.formattingContext = .beginningOfSentence
    let start = f.string(from: 123)
    f.formattingContext = .middleOfSentence
    let middle = f.string(from: 123)
    r.record("strings", [start, middle])
}
