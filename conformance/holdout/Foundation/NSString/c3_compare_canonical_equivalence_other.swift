// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c3_compare_canonical_equivalence_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let pairs: [(String, String)] = [("n\u{303}", "\u{F1}"), ("\u{2126}", "\u{3A9}"), ("\u{1E69}", "s\u{323}\u{307}")]
    r.record("none", pairs.map { cr(ns($0.0).compare($0.1)) })
    r.record("literal", pairs.map { cr(ns($0.0).compare($0.1, options: .literal)) })
}
