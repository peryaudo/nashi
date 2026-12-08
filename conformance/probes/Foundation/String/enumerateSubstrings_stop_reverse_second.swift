// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateSubstrings_stop_reverse_second(_ r: Recorder) {
    let text = "red green blue cyan"
    var seen: [String] = []
    text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: [.byWords, .reverse]) { substring, _, _, stop in
        seen.append(substring ?? "<nil>")
        if seen.count == 2 { stop = true }
    }
    r.record("seen", seen)
    var lines: [String] = []
    let multi = "a\nb\nc"
    multi.enumerateSubstrings(in: multi.startIndex..<multi.endIndex, options: [.byLines, .reverse]) { substring, _, _, stop in
        lines.append(substring ?? "<nil>")
        stop = true
    }
    r.record("lines", lines)
}
