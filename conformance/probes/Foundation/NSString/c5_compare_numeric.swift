// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c5_compare_numeric(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let thirty = String(repeating: "1", count: 29)
    let pairs: [(String, String)] = [("a2", "a10"), ("a007", "a7"), ("a1.5", "a1.10"), ("-5", "-3"), (thirty + "1", thirty + "2"), ("\u{FF11}\u{FF10}", "9"), ("a", "1")]
    r.record("numeric", pairs.map { cr(ns($0.0).compare($0.1, options: .numeric)) })
    r.record("none", pairs.map { cr(ns($0.0).compare($0.1)) })
}
