// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formattingContext_set_get_each(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    let contexts: [Formatter.Context] = [.unknown, .dynamic, .standalone, .listItem, .beginningOfSentence, .middleOfSentence]
    var read: [Bool] = []
    for context in contexts {
        f.formattingContext = context
        read.append(f.formattingContext == context)
    }
    r.record("readsBack", read)
}
