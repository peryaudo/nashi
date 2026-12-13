// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_sets_inputs_variant(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("punctuation", "!!(a.b)??".trimmingCharacters(in: .punctuationCharacters))
    r.record("tabs", "\t x \t".trimmingCharacters(in: .whitespaces))
    r.record("marksTail", sc("oe\u{302}\u{302}".trimmingCharacters(in: CharacterSet(charactersIn: "\u{302}"))))
    r.record("marksOnly", sc("\u{302}\u{302}".trimmingCharacters(in: CharacterSet(charactersIn: "\u{302}"))))
}
