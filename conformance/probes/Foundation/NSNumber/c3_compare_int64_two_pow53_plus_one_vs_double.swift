// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c3_compare_int64_two_pow53_plus_one_vs_double(_ r: Recorder) {
    func cmp(_ a: NSNumber, _ b: NSNumber) -> String {
        switch a.compare(b) {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    func both(_ a: NSNumber, _ b: NSNumber) -> [String] { [cmp(a, b), cmp(b, a)] }
    let a0 = NSNumber(value: Int64(9_007_199_254_740_993))
    let b0 = NSNumber(value: Double(9_007_199_254_740_992))
    r.record("int64TwoPow53Plus1_doubleTwoPow53", both(a0, b0))
}
