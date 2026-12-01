// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c7_compare_diacritic_width_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let resume = ns("na\u{EF}ve")
    r.record("diacritic", [cr(resume.compare("naive", options: .diacriticInsensitive)), cr(resume.compare("naive"))])
    let wide = ns("\u{FF58}\u{FF59}")
    r.record("width", [cr(wide.compare("xy", options: .widthInsensitive)), cr(wide.compare("xy"))])
    let all: NSString.CompareOptions = [.diacriticInsensitive, .widthInsensitive, .caseInsensitive]
    r.record("combined", [cr(ns("NA\u{CF}VE").compare("naive", options: all)), cr(ns("\u{FF38}\u{FF39}").compare("xy", options: all))])
}
