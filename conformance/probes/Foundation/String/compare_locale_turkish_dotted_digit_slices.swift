// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_turkish_dotted_digit_slices(_ r: Recorder) {
    let options: [(String, String.CompareOptions)] = [
        ("forced", [.numeric, .forcedOrdering, .diacriticInsensitive, .caseInsensitive]),
        ("unforced", [.numeric, .diacriticInsensitive, .caseInsensitive]),
    ]
    // I with U+0307 is the decomposed form of U+0130. The digit runs have equal values.
    let pairs: [(String, String, String)] = [
        ("formOnly", "I\u{307}7", "\u{130}7"),
        ("widthOnly", "\u{130}007", "\u{130}7"),
        ("decomposedLonger", "I\u{307}007", "\u{130}7"),
        ("decomposedShorter", "I\u{307}7", "\u{130}007"),
        ("lowerDecomposed", "i\u{307}07", "\u{130}7"),
        ("dottedPlain", "I\u{307}07", "i7"),
        ("dotlessControl", "I07", "\u{130}7"),
        ("twoRuns", "I\u{307}07x1", "\u{130}7x001"),
    ]
    for identifier in ["tr_TR", "en_US"] {
        let locale = Locale(identifier: identifier)
        for (name, a, b) in pairs {
            // Each operand is a slice, and compare is bounded to it within a longer receiver.
            let longA = "\u{1F600}" + a + "9z"
            let longB = "kk" + b + "3"
            let boundsA = longA.index(after: longA.startIndex)..<longA.unicodeScalars.index(longA.endIndex, offsetBy: -2)
            let boundsB = longB.index(longB.startIndex, offsetBy: 2)..<longB.unicodeScalars.index(before: longB.endIndex)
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
