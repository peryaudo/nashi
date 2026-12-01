// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x7_uppercased_then_compare_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let s = ns("\u{FB01}ne")
    let up = s.uppercased
    r.record("uppercased", u16(up))
    r.record("compare", [cr(s.compare(up, options: .caseInsensitive)), cr(ns(up).compare(s as String, options: .caseInsensitive))])
}
