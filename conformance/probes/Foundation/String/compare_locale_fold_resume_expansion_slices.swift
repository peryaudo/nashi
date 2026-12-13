// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_fold_resume_expansion_slices(_ r: Recorder) {
    let en = Locale(identifier: "en_US")
    func c(_ a: String, _ b: String, _ o: String.CompareOptions) -> Int {
        let left = ("\u{1F600}" + a).dropFirst()
        let right = ("k" + b).dropFirst()
        return left.compare(right, options: o, range: nil, locale: en).rawValue
    }
    r.record("zssAB", c("z\u{DF}", "zst", .caseInsensitive))
    r.record("zssBA", c("zst", "z\u{DF}", .caseInsensitive))
    r.record("numAB", c("\u{DF}7\u{E9}", "ss07\u{E8}", [.caseInsensitive, .numeric]))
    r.record("numBA", c("ss07\u{E8}", "\u{DF}7\u{E9}", [.caseInsensitive, .numeric]))
}
