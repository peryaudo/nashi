// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_numeric_supplementary_digits_dotted_slices(_ r: Recorder) {
    let sets: [(String, String.CompareOptions)] = [
        ("none", []),
        ("case", [.caseInsensitive]),
        ("numeric", [.numeric]),
        ("forced", [.forcedOrdering]),
        ("caseNumeric", [.caseInsensitive, .numeric]),
        ("caseForced", [.caseInsensitive, .forcedOrdering]),
        ("numericForced", [.numeric, .forcedOrdering]),
        ("all", [.caseInsensitive, .numeric, .forcedOrdering]),
    ]
    // U+104A0 to U+104A9 are Osmanya digits, U+1D7CE to U+1D7D7 bold digits. Both first runs
    // are worth 7, then comes dotted I, then a second run.
    let pairs: [(String, String, String)] = [
        ("scriptsOnly", "\u{104A7}I\u{307}2", "\u{1D7D5}I\u{307}2"),
        ("zeroAndForm", "\u{104A0}\u{104A7}I\u{307}2", "\u{1D7D5}\u{130}2"),
        ("asciiOther", "\u{104A7}\u{130}2", "007\u{130}2"),
        ("secondRunLonger", "\u{104A0}\u{104A7}\u{130}10", "\u{1D7D5}I\u{307}9"),
        ("secondRunScripts", "\u{1D7D5}i\u{104A2}", "\u{104A7}\u{130}\u{1D7D0}"),
        ("plainSecondRun", "\u{104A7}i2", "\u{1D7D5}I\u{307}\u{1D7CE}\u{1D7D0}"),
    ]
    for identifier in ["tr_TR", "en_US"] {
        let locale = Locale(identifier: identifier)
        for (name, a, b) in pairs {
            let longA = "\u{1F600}" + a + "9z"
            let longB = "kk" + b + "3"
            let left = longA[longA.unicodeScalars.index(after: longA.startIndex)..<longA.unicodeScalars.index(longA.endIndex, offsetBy: -2)]
            let right = longB[longB.index(longB.startIndex, offsetBy: 2)..<longB.unicodeScalars.index(before: longB.endIndex)]
            for (choice, option) in sets {
                let ab = left.compare(right, options: option, locale: locale)
                let ba = right.compare(left, options: option, locale: locale)
                r.record("\(identifier) \(name) \(choice) AB", ab.rawValue)
                r.record("\(identifier) \(name) \(choice) BA", ba.rawValue)
            }
        }
    }
}
