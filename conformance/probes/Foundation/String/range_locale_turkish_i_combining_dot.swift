// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_locale_turkish_i_combining_dot(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "DI\u{307}Z"
    r.record("noLocale", off(text.range(of: "di", options: .caseInsensitive, locale: nil), text))
    r.record("turkish", off(text.range(of: "di", options: .caseInsensitive, locale: Locale(identifier: "tr_TR")), text))
    r.record("turkishDotless", off(text.range(of: "d\u{131}", options: .caseInsensitive, locale: Locale(identifier: "tr_TR")), text))
}
