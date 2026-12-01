// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c9_caseInsensitiveCompare_forwards_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let pairs: [(String, String)] = [("hELLO", "Hello"), ("\u{DF}", "SS"), ("\u{131}", "I"), ("Zz", "zZ"), ("b", "C")]
    r.record("equal_results", pairs.map { ns($0.0).caseInsensitiveCompare($0.1) == ns($0.0).compare($0.1, options: .caseInsensitive) })
    r.record("results", pairs.map { cr(ns($0.0).caseInsensitiveCompare($0.1)) })
}
