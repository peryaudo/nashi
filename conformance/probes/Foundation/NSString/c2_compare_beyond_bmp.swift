// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c2_compare_beyond_bmp(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    r.record("ffff_10000", [cr(ns("\u{FFFF}").compare("\u{10000}")), cr(ns("\u{10000}").compare("\u{FFFF}"))])
    r.record("e000_1f600", [cr(ns("\u{E000}").compare("\u{1F600}")), cr(ns("\u{1F600}").compare("\u{E000}"))])
}
