// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c4_compare_case_insensitive_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let pairs: [(String, String)] = [("hELLO", "Hello"), ("\u{DF}", "SS"), ("\u{131}", "I"), ("\u{3A3}", "\u{3C2}"), ("b", "C")]
    r.record("caseInsensitive", pairs.map { cr(ns($0.0).compare($0.1, options: .caseInsensitive)) })
    r.record("none", pairs.map { cr(ns($0.0).compare($0.1)) })
}
