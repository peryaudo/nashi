// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_matches_data(_ r: Recorder) {
    let samples = ["abc", "\u{E9}", "\u{20AC}", "\u{3042}", "\u{1F600}"]
    let encodings: [String.Encoding] = [.ascii, .isoLatin1, .windowsCP1252, .shiftJIS, .utf8]
    var agree = true
    for sample in samples {
        for encoding in encodings where sample.canBeConverted(to: encoding) != (sample.data(using: encoding) != nil) {
            agree = false
        }
    }
    r.record("agree", agree)
}
