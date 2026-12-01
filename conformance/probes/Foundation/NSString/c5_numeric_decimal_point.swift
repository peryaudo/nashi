// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c5_numeric_decimal_point(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    r.record("result", cr(ns("a1.5").compare("a1.10", options: .numeric)))
}
