// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c8_compare_with_range_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let s = ns("--hi--")
    r.record("middle", cr(s.compare("hi", options: [], range: NSRange(location: 2, length: 2))))
    r.record("empty_vs_empty", cr(s.compare("", options: [], range: NSRange(location: 0, length: 0))))
    r.record("empty_vs_a", cr(s.compare("-", options: [], range: NSRange(location: 6, length: 0))))
    r.record("full_range", [cr(s.compare("--hi-", options: [], range: NSRange(location: 0, length: 6))), cr(s.compare("--hi-", options: []))])
    let composed = ns("qo\u{308}r")
    r.record("one_composed", cr(composed.compare("\u{F6}", options: [], range: NSRange(location: 1, length: 2))))
}
