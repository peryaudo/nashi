// SPDX-License-Identifier: Apache-2.0
// U5: each Formatter.Context case read back.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_set_formattingContext(_ r: Recorder) {
    let f = ByteCountFormatter()
    var read: [Int] = []
    let cases: [Formatter.Context] = [.dynamic, .standalone, .listItem, .beginningOfSentence, .middleOfSentence, .unknown]
    for context in cases {
        f.formattingContext = context
        read.append(f.formattingContext.rawValue)
    }
    r.record("read", read)
}
