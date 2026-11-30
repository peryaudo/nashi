// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c8_compare_nan_vs_nan(_ r: Recorder) {
    func cmp(_ a: NSNumber, _ b: NSNumber) -> String {
        switch a.compare(b) {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    func both(_ a: NSNumber, _ b: NSNumber) -> [String] { [cmp(a, b), cmp(b, a)] }
    let nan = NSNumber(value: Double.nan)
    let other = NSNumber(value: Double.nan)
    r.record("other", both(nan, other))
    r.record("itself", cmp(nan, nan))
}
