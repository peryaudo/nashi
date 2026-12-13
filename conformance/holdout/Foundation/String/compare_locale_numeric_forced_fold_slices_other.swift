// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_numeric_forced_fold_slices_other(_ r: Recorder) {
    let de = Locale(identifier: "de_DE")
    let options: [(String, String.CompareOptions)] = [
        ("all", [.numeric, .forcedOrdering, .diacriticInsensitive, .caseInsensitive]),
        ("unforced", [.numeric, .diacriticInsensitive, .caseInsensitive]),
    ]
    let pairs: [(String, String, String)] = [
        ("larger", "Fu\u{DF}3", "FUSS21"),
        ("zeros", "ma\u{DF}005", "MASS5"),
        ("ligature", "\u{FB02}\u{FC}6", "FLU15"),
    ]
    for (name, a, b) in pairs {
        let left = ("\u{1F680}\u{1F680}" + a).dropFirst(2)
        let right = ("q" + b).dropFirst()
        for (choice, option) in options {
            r.record("\(name) \(choice) AB", left.compare(right, options: option, range: nil, locale: de).rawValue)
            r.record("\(name) \(choice) BA", right.compare(left, options: option, range: nil, locale: de).rawValue)
        }
    }
}
