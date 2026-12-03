// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a8_numeric_a1_vs_a01_forced(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    r.record("result", cr(ns("a1").compare("a01", options: [.numeric, .forcedOrdering])))
}
