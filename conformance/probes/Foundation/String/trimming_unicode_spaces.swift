// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_unicode_spaces(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let text = "\u{A0}\u{2003}\u{3000}\u{200B}\u{FEFF}a\u{85}\u{2028}\u{180E}\u{200B}"
    r.record("value", sc(text.trimmingCharacters(in: .whitespacesAndNewlines)))
}
