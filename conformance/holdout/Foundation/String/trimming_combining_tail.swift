// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_combining_tail(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("ae\u{301}".trimmingCharacters(in: CharacterSet(charactersIn: "\u{301}"))))
}
