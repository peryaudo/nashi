// SPDX-License-Identifier: Apache-2.0
// U23: each formattingContext for 0.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_context_zero_without_count(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesCount = false
    let cases: [Formatter.Context] = [.unknown, .dynamic, .standalone, .listItem, .beginningOfSentence, .middleOfSentence]
    r.record("text", cases.map { context -> String in
        f.formattingContext = context
        return f.string(fromByteCount: 0)
    })
}
