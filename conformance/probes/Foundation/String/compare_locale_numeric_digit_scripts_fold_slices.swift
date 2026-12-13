// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_numeric_digit_scripts_fold_slices(_ r: Recorder) {
    let base: String.CompareOptions = [.numeric, .widthInsensitive, .caseInsensitive]
    let options: [(String, String.CompareOptions)] = [
        ("unforced", base),
        ("forced", base.union(.forcedOrdering)),
    ]
    // U+0660...U+0669 are Arabic-Indic digits, U+FF10...U+FF19 full-width ones.
    let pairs: [(String, String, String)] = [
        ("arabicAscii", "\u{660}\u{667}", "7"),
        ("arabicFullwidth", "\u{667}", "\u{FF10}\u{FF17}"),
        ("dottedArabicAscii", "\u{660}\u{667}\u{130}3", "7i\u{307}003"),
        ("dottedArabicFullwidth", "\u{667}I\u{307}12", "\u{FF10}\u{FF17}\u{130}012"),
        ("dottedAsciiFullwidth", "007\u{130}5", "\u{FF17}\u{130}\u{FF10}\u{FF15}"),
        ("dottedSecondLarger", "\u{667}\u{130}10", "007\u{130}\u{669}"),
        ("sharpSArabicAscii", "\u{660}\u{667}\u{DF}4", "7SS004"),
        ("sharpSFullwidthArabic", "\u{FF17}\u{DF}\u{664}", "007ss4"),
        ("sharpSSecondLarger", "007\u{DF}\u{661}\u{662}", "\u{667}SS9"),
        ("dottedSecondArabic", "7\u{130}\u{662}", "\u{667}\u{130}\u{FF12}"),
        ("dotlessControl", "\u{667}\u{131}3", "7I3"),
    ]
    let locales: [(String, Locale?)] = [
        ("nil", nil),
        ("tr_TR", Locale(identifier: "tr_TR")),
        ("ar_EG", Locale(identifier: "ar_EG")),
    ]
    for (localeName, locale) in locales {
        for (name, a, b) in pairs {
            // Each operand is a slice, and compare is bounded to it within a longer receiver.
            let longA = "\u{1F600}" + a + "9z"
            let longB = "kk" + b + "3"
            let boundsA = longA.unicodeScalars.index(after: longA.startIndex)..<longA.unicodeScalars.index(longA.endIndex, offsetBy: -2)
            let boundsB = longB.unicodeScalars.index(longB.startIndex, offsetBy: 2)..<longB.unicodeScalars.index(before: longB.endIndex)
            let left = longA.dropFirst()
            let right = longB.dropFirst()
            for (choice, option) in options {
                let ab = left.compare(longB[boundsB], options: option, range: boundsA, locale: locale)
                let ba = right.compare(longA[boundsA], options: option, range: boundsB, locale: locale)
                r.record("\(localeName) \(name) \(choice) AB", ab.rawValue)
                r.record("\(localeName) \(name) \(choice) BA", ba.rawValue)
            }
        }
    }
}
