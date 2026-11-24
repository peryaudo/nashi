// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_locale_turkish_dotted(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("noLocale", sc("\u{130}".folding(options: .caseInsensitive, locale: nil)))
    r.record("turkish", sc("\u{130}".folding(options: .caseInsensitive, locale: Locale(identifier: "tr_TR"))))
}
