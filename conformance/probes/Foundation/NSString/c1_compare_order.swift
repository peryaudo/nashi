// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c1_compare_order(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let pairs: [(String, String)] = [("a", "B"), ("Z", "a"), ("\u{E9}", "f"), ("a", "_"), ("abc", "abd"), ("abc", "abcd"), ("", "a"), ("", "")]
    r.record("forward", pairs.map { cr(ns($0.0).compare($0.1)) })
    r.record("reverse", pairs.map { cr(ns($0.1).compare($0.0)) })
}
