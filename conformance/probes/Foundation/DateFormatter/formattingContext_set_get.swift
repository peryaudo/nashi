// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_formattingContext_set_get(_ r: Recorder) {
    let f = DateFormatter()
    var kept: [Bool] = []
    for context in [Formatter.Context.dynamic, .standalone, .listItem, .beginningOfSentence, .middleOfSentence, .unknown] {
        f.formattingContext = context
        kept.append(f.formattingContext == context)
    }
    r.record("kept", kept)
}
