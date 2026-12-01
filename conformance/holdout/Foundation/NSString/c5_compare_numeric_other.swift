// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c5_compare_numeric_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let thirty = String(repeating: "1", count: 31)
    let pairs: [(String, String)] = [("b3", "b20"), ("x0010", "x10"), ("v2.9", "v2.10"), ("-1", "-2"), (thirty + "9", thirty + "8"), ("\u{FF15}", "12"), ("B", "0")]
    r.record("numeric", pairs.map { cr(ns($0.0).compare($0.1, options: .numeric)) })
    r.record("none", pairs.map { cr(ns($0.0).compare($0.1)) })
}
