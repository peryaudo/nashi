// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_numeric_width_dotted_fold_slices(_ r: Recorder) {
    let base: String.CompareOptions = [.numeric, .widthInsensitive, .caseInsensitive]
    let options: [(String, String.CompareOptions)] = [
        ("unforced", base),
        ("forced", base.union(.forcedOrdering)),
        ("diacritic", base.union(.diacriticInsensitive)),
        ("diacriticForced", base.union([.diacriticInsensitive, .forcedOrdering])),
    ]
    // Every pair starts with digit runs of equal value; dotted I or a folding expansion follows.
    let pairs: [(String, String, String)] = [
        ("dottedForm", "7\u{130}a", "007I\u{307}a"),
        ("dottedThenTail", "007I\u{307}a", "7\u{130}b"),
        ("fullwidthDigitDotted", "\u{FF17}\u{130}x", "7\u{FF29}\u{307}x"),
        ("dottedPlain", "07\u{130}", "7i"),
        ("fullwidthDotless", "07\u{FF29}", "7\u{131}"),
        ("sharpSThenTail", "007\u{DF}a", "7SSb"),
        ("fullwidthSharpS", "7\u{DF}", "007\u{FF33}\u{FF33}"),
        ("ligature", "\u{FF17}\u{FB01}2", "7FI02"),
        ("secondRun", "7\u{130}003x", "007\u{FF49}\u{307}3x"),
        ("secondRunLarger", "007\u{DF}4", "7\u{FF33}\u{FF33}12"),
    ]
    for identifier in ["tr_TR", "en_US"] {
        let locale = Locale(identifier: identifier)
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
                r.record("\(identifier) \(name) \(choice) AB", ab.rawValue)
                r.record("\(identifier) \(name) \(choice) BA", ba.rawValue)
            }
        }
    }
}
