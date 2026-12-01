// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k2_default_compare(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let s = ns("banana")
    let part = NSRange(location: 1, length: 4)
    r.record("default", cr(s.compare("anan", range: part)))
    r.record("empty_options", cr(s.compare("anan", options: [], range: part)))
}
