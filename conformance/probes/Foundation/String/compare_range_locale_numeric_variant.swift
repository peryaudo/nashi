// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_range_locale_numeric_variant(_ r: Recorder) {
    func ix(_ s: String, _ n: Int) -> String.Index {
        String.Index(utf16Offset: n, in: s)
    }
    let text = "##Item##"
    r.record("caseRange", text.compare("item", options: .caseInsensitive, range: ix(text, 2)..<ix(text, 6)).rawValue)
    r.record("forcedBoth", "abc".compare("ABC", options: [.caseInsensitive, .forcedOrdering]).rawValue)
    r.record("literalMarks", "e\u{301}".compare("\u{E9}", options: .literal).rawValue)
    r.record("numeric", "r1.12".compare("r1.9", options: .numeric).rawValue)
    r.record("swedishO", "\u{E4}".compare("z", locale: Locale(identifier: "sv_SE")).rawValue)
    r.record("noLocaleO", "\u{E4}".compare("z", locale: nil).rawValue)
}
