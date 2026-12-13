// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_locale_fold_resume_accents(_ r: Recorder) {
    let en = Locale(identifier: "en_US")
    func c(_ a: String, _ b: String, _ o: String.CompareOptions) -> Int {
        a.compare(b, options: o, range: nil, locale: en).rawValue
    }
    r.record("coteAB", c("c\u{F4}t\u{E9}", "cote", []))
    r.record("coteBA", c("cote", "c\u{F4}t\u{E9}", []))
    r.record("fileAB", c("f\u{EE}le2", "file10", []))
    r.record("fileBA", c("file10", "f\u{EE}le2", []))
    r.record("fileNumAB", c("f\u{EE}le2", "file10", .numeric))
    r.record("fileNumBA", c("file10", "f\u{EE}le2", .numeric))
}
