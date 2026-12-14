// SPDX-License-Identifier: Apache-2.0
// formattingContext with other counts and styles.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_context(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    let cases: [Formatter.Context] = [.middleOfSentence, .beginningOfSentence, .listItem, .standalone, .dynamic]
    r.record("text", cases.map { context -> [String] in
        f.formattingContext = context
        return [f.string(fromByteCount: 0), f.string(fromByteCount: 1), f.string(fromByteCount: 4096)]
    })
}
