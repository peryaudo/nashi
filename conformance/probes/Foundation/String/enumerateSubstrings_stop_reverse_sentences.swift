// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateSubstrings_stop_reverse_sentences(_ r: Recorder) {
    let text = "One. Two. Three."
    var seen: [String] = []
    text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: [.bySentences, .reverse]) { substring, _, _, stop in
        seen.append(substring ?? "<nil>")
        stop = true
    }
    r.record("seen", seen)
    var words: [String] = []
    text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: [.byWords, .reverse]) { substring, _, _, stop in
        words.append(substring ?? "<nil>")
        if words.count == 2 { stop = true }
    }
    r.record("words", words)
}
