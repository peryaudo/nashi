// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_numeric_supplementary_digits_dotted_slices_other(_ r: Recorder) {
    let sets: [(String, String.CompareOptions)] = [
        ("case", [.caseInsensitive]),
        ("numeric", [.numeric]),
        ("forced", [.forcedOrdering]),
        ("caseNumeric", [.caseInsensitive, .numeric]),
        ("caseForced", [.caseInsensitive, .forcedOrdering]),
        ("numericForced", [.numeric, .forcedOrdering]),
        ("all", [.caseInsensitive, .numeric, .forcedOrdering]),
    ]
    // Mathematical double-struck 4 is U+1D7DC, monospace 4 U+1D7FA, Brahmi 4 U+1106A.
    let pairs: [(String, String, String)] = [
        ("scriptsOnly", "\u{1D7DC}I\u{307}5", "\u{1106A}I\u{307}5"),
        ("zeroAndForm", "\u{11066}\u{1106A}\u{130}5", "\u{1D7FA}I\u{307}5"),
        ("asciiOther", "\u{1D7FA}I\u{307}5", "04\u{130}5"),
        ("secondRunLonger", "\u{1106A}I\u{307}21", "\u{1D7D8}\u{1D7DC}\u{130}8"),
        ("secondRunScripts", "\u{1D7FA}\u{130}\u{1106B}", "\u{1D7DC}i\u{1D7DB}"),
    ]
    for identifier in ["tr_TR", "en_US"] {
        let locale = Locale(identifier: identifier)
        for (name, a, b) in pairs {
            let longA = "\u{20BB7}" + a + "4q"
            let longB = "mmm" + b + "8"
            let left = longA[longA.unicodeScalars.index(after: longA.startIndex)..<longA.unicodeScalars.index(longA.endIndex, offsetBy: -2)]
            let right = longB[longB.index(longB.startIndex, offsetBy: 3)..<longB.unicodeScalars.index(before: longB.endIndex)]
            for (choice, option) in sets {
                let ab = left.compare(right, options: option, locale: locale)
                let ba = right.compare(left, options: option, locale: locale)
                r.record("\(identifier) \(name) \(choice) AB", ab.rawValue)
                r.record("\(identifier) \(name) \(choice) BA", ba.rawValue)
            }
        }
    }
}
