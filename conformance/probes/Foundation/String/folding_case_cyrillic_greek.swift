// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_case_cyrillic_greek(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("cyrillic", sc("\u{416}\u{423}\u{41A}".folding(options: .caseInsensitive, locale: nil)))
    r.record("greekSigma", sc("\u{3A3}\u{3C2}".folding(options: .caseInsensitive, locale: nil)))
    r.record("german", sc("\u{DF}".folding(options: .caseInsensitive, locale: nil)))
}
