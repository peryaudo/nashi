// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_fold_resume_slices_other(_ r: Recorder) {
    let en = Locale(identifier: "en_US")
    func c(_ a: String, _ b: String, _ o: String.CompareOptions) -> Int {
        let left = ("\u{1F600}" + a).dropFirst()
        let right = ("k" + b).dropFirst()
        return left.compare(right, options: o, range: nil, locale: en).rawValue
    }
    r.record("pecheAB", c("p\u{EA}ch\u{E9}", "peche", []))
    r.record("pecheBA", c("peche", "p\u{EA}ch\u{E9}", []))
    r.record("massAB", c("ma\u{DF}9", "mass08", [.caseInsensitive, .numeric]))
    r.record("massBA", c("mass08", "ma\u{DF}9", [.caseInsensitive, .numeric]))
}
