// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_final_sigma(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("\u{39F}\u{3A3}".folding(options: .caseInsensitive, locale: nil)))
    r.record("existingFinal", sc("\u{3C2}".folding(options: .caseInsensitive, locale: nil)))
}
