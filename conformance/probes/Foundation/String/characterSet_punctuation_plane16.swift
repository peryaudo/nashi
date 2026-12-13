// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_characterSet_punctuation_plane16(_ r: Recorder) {
    var runs: [[Int]] = []
    for v in 0x100000...0x10FFFF {
        guard let s = Unicode.Scalar(UInt32(v)), CharacterSet.punctuationCharacters.contains(s) else { continue }
        if let last = runs.last, last[1] == v - 1 { runs[runs.count - 1][1] = v } else { runs.append([v, v]) }
    }
    r.record("runs", runs)
}
