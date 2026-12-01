// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c9_caseInsensitiveCompare_forwards(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let pairs: [(String, String)] = [("abc", "ABC"), ("stra\u{DF}e", "STRASSE"), ("\u{130}", "i"), ("\u{3C2}", "\u{3C3}"), ("a", "B")]
    r.record("equal_results", pairs.map { ns($0.0).caseInsensitiveCompare($0.1) == ns($0.0).compare($0.1, options: .caseInsensitive) })
    r.record("results", pairs.map { cr(ns($0.0).caseInsensitiveCompare($0.1)) })
}
