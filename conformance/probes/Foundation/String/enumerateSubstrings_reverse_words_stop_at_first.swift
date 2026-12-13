// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateSubstrings_reverse_words_stop_at_first(_ r: Recorder) {
    let text = "north south west"
    var seen: [String] = []
    text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: [.byWords, .reverse]) { substring, _, _, stop in
        seen.append(substring ?? "<nil>")
        stop = true
    }
    r.record("seen", seen)
}
