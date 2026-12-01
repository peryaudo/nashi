// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c9_caseInsensitiveCompare_final_sigma(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let s = ns("\u{3C2}")
    r.record("caseInsensitiveCompare", cr(s.caseInsensitiveCompare("\u{3C3}")))
    r.record("compare_options", cr(s.compare("\u{3C3}", options: .caseInsensitive)))
}
