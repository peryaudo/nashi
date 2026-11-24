// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_combining(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("leadingBase", sc("e\u{301}a".trimmingCharacters(in: CharacterSet(charactersIn: "e"))))
    r.record("precomposed", sc("\u{E9}a".trimmingCharacters(in: CharacterSet(charactersIn: "e"))))
}
