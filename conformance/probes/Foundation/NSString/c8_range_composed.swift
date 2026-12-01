// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c8_range_composed(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    r.record("result", cr(ns("ae\u{301}z").compare("\u{E9}", options: [], range: NSRange(location: 1, length: 2))))
}
