// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_locale_turkish_capital_dot(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let text = "\u{130}ZM\u{130}R"
    r.record("noLocale", sc(text.folding(options: .caseInsensitive, locale: nil)))
    r.record("english", sc(text.folding(options: .caseInsensitive, locale: Locale(identifier: "en_US"))))
    r.record("turkish", sc(text.folding(options: .caseInsensitive, locale: Locale(identifier: "tr_TR"))))
}
