// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c7_compare_diacritic_width(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let resume = ns("r\u{E9}sum\u{E9}")
    r.record("diacritic", [cr(resume.compare("resume", options: .diacriticInsensitive)), cr(resume.compare("resume"))])
    let wide = ns("\u{FF41}\u{FF42}\u{FF43}")
    r.record("width", [cr(wide.compare("abc", options: .widthInsensitive)), cr(wide.compare("abc"))])
    let all: NSString.CompareOptions = [.diacriticInsensitive, .widthInsensitive, .caseInsensitive]
    r.record("combined", [cr(ns("R\u{C9}SUM\u{C9}").compare("resume", options: all)), cr(ns("\u{FF21}\u{FF22}\u{FF23}").compare("abc", options: all))])
}
