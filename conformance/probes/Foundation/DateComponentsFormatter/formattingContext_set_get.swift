// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_formattingContext_set_get(_ r: Recorder) {
    let f = DateComponentsFormatter()
    f.formattingContext = .unknown
    r.record("unknown", f.formattingContext.rawValue)
    f.formattingContext = .dynamic
    r.record("dynamic", f.formattingContext.rawValue)
    f.formattingContext = .standalone
    r.record("standalone", f.formattingContext.rawValue)
    f.formattingContext = .listItem
    r.record("listItem", f.formattingContext.rawValue)
    f.formattingContext = .beginningOfSentence
    r.record("beginningOfSentence", f.formattingContext.rawValue)
    f.formattingContext = .middleOfSentence
    r.record("middleOfSentence", f.formattingContext.rawValue)
}
