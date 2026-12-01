// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c1_compare_order_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let pairs: [(String, String)] = [("b", "C"), ("Y", "b"), ("\u{F1}", "o"), ("~", "a"), ("A", "b"), ("xy", "x"), ("1", "A"), ("q", "q")]
    r.record("forward", pairs.map { cr(ns($0.0).compare($0.1)) })
    r.record("reverse", pairs.map { cr(ns($0.1).compare($0.0)) })
}
