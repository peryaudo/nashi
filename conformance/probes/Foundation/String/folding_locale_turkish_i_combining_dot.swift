// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_locale_turkish_i_combining_dot(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let text = "I\u{307}"
    r.record("noLocale", sc(text.folding(options: .caseInsensitive, locale: nil)))
    r.record("english", sc(text.folding(options: .caseInsensitive, locale: Locale(identifier: "en_US"))))
    r.record("turkish", sc(text.folding(options: .caseInsensitive, locale: Locale(identifier: "tr_TR"))))
    r.record("inWord", sc("DI\u{307}Z".folding(options: .caseInsensitive, locale: Locale(identifier: "tr_TR"))))
}
