// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_fold_resume_accents_slices(_ r: Recorder) {
    let en = Locale(identifier: "en_US")
    func c(_ a: String, _ b: String, _ o: String.CompareOptions) -> Int {
        let left = ("\u{1F600}" + a).dropFirst()
        let right = ("k" + b).dropFirst()
        return left.compare(right, options: o, range: nil, locale: en).rawValue
    }
    r.record("coteAB", c("c\u{F4}t\u{E9}", "cote", []))
    r.record("coteBA", c("cote", "c\u{F4}t\u{E9}", []))
    r.record("fileAB", c("f\u{EE}le2", "file10", []))
    r.record("fileBA", c("file10", "f\u{EE}le2", []))
    r.record("fileNumAB", c("f\u{EE}le2", "file10", .numeric))
    r.record("fileNumBA", c("file10", "f\u{EE}le2", .numeric))
}
