// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_equivalent_class_case_setting_inside_grapheme(_ r: Recorder) {
    // UTF-16: x 3, U+0301 4, q 5, d 6. Every search starts at the mark, inside x's grapheme.
    let base = "zz-x\u{301}qd--"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    func search(_ name: String, _ pattern: String, ignoringCase: Bool) {
        var options: String.CompareOptions = [.regularExpression]
        if ignoringCase { options.insert(.caseInsensitive) }
        let found = slice.range(of: pattern, options: options, range: at(4)..<at(7), locale: nil)
        r.record("\(name) unanchored", off(found))
        let prefix = slice.range(of: pattern, options: options.union(.anchored), range: at(4)..<at(7), locale: nil)
        r.record("\(name) anchored", off(prefix))
    }
    // Each pair of patterns is equal as Swift strings. No other probe uses any of them.
    // Control: a decomposed class whose precomposed spelling is never searched.
    search("controlSensitive", "[c-e\u{301}]", ignoringCase: false)
    // Precomposed ignoring case first, then decomposed with case, then decomposed ignoring case.
    search("first precomposedInsensitive", "[a-\u{E9}]", ignoringCase: true)
    search("first decomposedSensitive", "[a-e\u{301}]", ignoringCase: false)
    search("first decomposedInsensitive", "[a-e\u{301}]", ignoringCase: true)
    // The settings exchanged.
    search("second precomposedSensitive", "[d-\u{E9}]", ignoringCase: false)
    search("second decomposedInsensitive", "[d-e\u{301}]", ignoringCase: true)
    search("second decomposedSensitive", "[d-e\u{301}]", ignoringCase: false)
}
