// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateSubstrings_stop_reverse(_ r: Recorder) {
    let text = "w1 w2 w3"
    var seen: [String] = []
    text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: [.byWords, .reverse]) { substring, _, _, stop in
        seen.append(substring ?? "<nil>")
        stop = true
    }
    r.record("seen", seen)
}
