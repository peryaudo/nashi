// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_numeric_forced_fold_slices(_ r: Recorder) {
    let en = Locale(identifier: "en_US")
    let options: [(String, String.CompareOptions)] = [
        ("all", [.numeric, .forcedOrdering, .diacriticInsensitive, .caseInsensitive]),
        ("unforced", [.numeric, .diacriticInsensitive, .caseInsensitive]),
    ]
    let pairs: [(String, String, String)] = [
        ("largerDigit", "\u{DF}2", "SS10"),
        ("largerAfterSharpS", "\u{DF}10", "ss9"),
        ("leadingZero", "\u{DF}7", "SS007"),
        ("leadingZeroThenAccent", "\u{DF}07\u{E9}", "ss7e"),
        ("ligature", "\u{FB01}3x", "FI12x"),
        ("ligatureZero", "\u{FB01}05", "FI5"),
        ("accentThenDigit", "\u{E9}\u{DF}4", "ess30"),
        ("equalDigits", "\u{DF}8", "SS8"),
    ]
    for (name, a, b) in pairs {
        let left = ("\u{1F600}" + a).dropFirst()
        let right = ("kk" + b).dropFirst(2)
        for (choice, option) in options {
            r.record("\(name) \(choice) AB", left.compare(right, options: option, range: nil, locale: en).rawValue)
            r.record("\(name) \(choice) BA", right.compare(left, options: option, range: nil, locale: en).rawValue)
        }
    }
}
