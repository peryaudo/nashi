// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c8_compare_with_range(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let s = ns("xxabcxx")
    r.record("middle", cr(s.compare("abc", options: [], range: NSRange(location: 2, length: 3))))
    r.record("empty_vs_empty", cr(s.compare("", options: [], range: NSRange(location: 3, length: 0))))
    r.record("empty_vs_a", cr(s.compare("a", options: [], range: NSRange(location: 3, length: 0))))
    r.record("full_range", [cr(s.compare("xxabd", options: [], range: NSRange(location: 0, length: 7))), cr(s.compare("xxabd", options: []))])
    let composed = ns("ae\u{301}z")
    r.record("one_composed", cr(composed.compare("\u{E9}", options: [], range: NSRange(location: 1, length: 2))))
}
