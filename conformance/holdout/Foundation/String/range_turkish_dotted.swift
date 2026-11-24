// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_turkish_dotted(_ r: Recorder) {
    func off(_ range: Range<String.Index>?, _ s: String) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let text = "istanbul"
    let dotted = "\u{130}"
    r.record("noLocale", off(text.range(of: dotted, options: .caseInsensitive, locale: nil), text))
    r.record("turkish", off(text.range(of: dotted, options: .caseInsensitive, locale: Locale(identifier: "tr_TR")), text))
}
