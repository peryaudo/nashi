// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c8_range_full_equals_options(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let s = ns("abc")
    r.record("with_range", cr(s.compare("abd", options: [], range: NSRange(location: 0, length: 3))))
    r.record("without_range", cr(s.compare("abd", options: [])))
}
