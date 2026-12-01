// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c9_caseInsensitiveCompare_dotted_I(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let s = ns("\u{130}")
    r.record("caseInsensitiveCompare", cr(s.caseInsensitiveCompare("i")))
    r.record("compare_options", cr(s.compare("i", options: .caseInsensitive)))
}
