// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c2_compare_beyond_bmp_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    r.record("fffd_1f44d", [cr(ns("\u{FFFD}").compare("\u{1F44D}")), cr(ns("\u{1F44D}").compare("\u{FFFD}"))])
    r.record("f8ff_10400", [cr(ns("\u{F8FF}").compare("\u{10400}")), cr(ns("\u{10400}").compare("\u{F8FF}"))])
}
