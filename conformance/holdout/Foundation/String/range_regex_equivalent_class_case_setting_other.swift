// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_equivalent_class_case_setting_other(_ r: Recorder) {
    // UTF-16: k 3, U+0303 4, r 5, m 6. Every search starts at the mark, inside k's grapheme.
    let base = "zz-k\u{303}rm--"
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
    search("controlSensitive", "[d-n\u{303}]", ignoringCase: false)
    // Precomposed ignoring case first, then decomposed with case, then decomposed ignoring case.
    search("first precomposedInsensitive", "[b-\u{F1}]", ignoringCase: true)
    search("first decomposedSensitive", "[b-n\u{303}]", ignoringCase: false)
    search("first decomposedInsensitive", "[b-n\u{303}]", ignoringCase: true)
    // The settings exchanged.
    search("second precomposedSensitive", "[e-\u{F1}]", ignoringCase: false)
    search("second decomposedInsensitive", "[e-n\u{303}]", ignoringCase: true)
    search("second decomposedSensitive", "[e-n\u{303}]", ignoringCase: false)
}
