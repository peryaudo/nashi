// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateSubstrings_stop(_ r: Recorder) {
    let text = "a b c d"
    var seen: [String] = []
    text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: .byWords) { substring, _, _, stop in
        seen.append(substring ?? "<nil>")
        if seen.count == 2 { stop = true }
    }
    r.record("seen", seen)
}
