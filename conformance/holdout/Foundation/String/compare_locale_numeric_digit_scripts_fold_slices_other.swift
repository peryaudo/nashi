// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_numeric_digit_scripts_fold_slices_other(_ r: Recorder) {
    let base: String.CompareOptions = [.numeric, .widthInsensitive, .caseInsensitive]
    let options: [(String, String.CompareOptions)] = [
        ("unforced", base),
        ("forced", base.union(.forcedOrdering)),
    ]
    let pairs: [(String, String, String)] = [
        ("dotted", "\u{660}\u{662}\u{664}\u{130}8", "24I\u{307}08"),
        ("dottedFullwidth", "\u{FF12}\u{FF14}\u{130}\u{665}", "\u{662}\u{664}i6"),
        ("ligature", "\u{665}\u{FB00}31", "005FF\u{663}\u{661}"),
        ("sharpS", "31\u{DF}\u{660}\u{662}", "\u{663}\u{661}\u{FF33}\u{FF33}2"),
    ]
    let locales: [(String, Locale?)] = [
        ("nil", nil),
        ("tr_TR", Locale(identifier: "tr_TR")),
        ("ar_EG", Locale(identifier: "ar_EG")),
    ]
    for (localeName, locale) in locales {
        for (name, a, b) in pairs {
            let longA = "[\u{1F680}" + a + "x"
            let longB = "q" + b + "5y"
            let boundsA = longA.unicodeScalars.index(longA.startIndex, offsetBy: 2)..<longA.unicodeScalars.index(before: longA.endIndex)
            let boundsB = longB.unicodeScalars.index(after: longB.startIndex)..<longB.unicodeScalars.index(longB.endIndex, offsetBy: -2)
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
