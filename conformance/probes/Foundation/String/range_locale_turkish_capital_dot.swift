// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_locale_turkish_capital_dot(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "\u{130}ZM\u{130}R"
    r.record("noLocale", off(text.range(of: "i", options: .caseInsensitive, locale: nil), text))
    r.record("turkish", off(text.range(of: "i", options: .caseInsensitive, locale: Locale(identifier: "tr_TR")), text))
    r.record("azerbaijani", off(text.range(of: "i", options: .caseInsensitive, locale: Locale(identifier: "az_AZ")), text))
    r.record("english", off(text.range(of: "i", options: .caseInsensitive, locale: Locale(identifier: "en_US")), text))
}
