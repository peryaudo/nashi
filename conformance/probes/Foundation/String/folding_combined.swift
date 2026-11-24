// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_combined(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("\u{C9}\u{FF34}\u{C9}".folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)))
}
