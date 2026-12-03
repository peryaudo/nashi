// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a6_compare_hangul_vs_jamo_z_reversed(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    r.record("result", cr(ns("\u{1100}z").compare("\u{AC00}")))
}
