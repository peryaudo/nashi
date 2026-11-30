// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c8_compare_nan_vs_zero_and_float_nan(_ r: Recorder) {
    func cmp(_ a: NSNumber, _ b: NSNumber) -> String {
        switch a.compare(b) {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    func both(_ a: NSNumber, _ b: NSNumber) -> [String] { [cmp(a, b), cmp(b, a)] }
    let a0 = NSNumber(value: Double.nan)
    let b0 = NSNumber(value: Int(0))
    r.record("nanZero", both(a0, b0))
    let a1 = NSNumber(value: Double.nan)
    let b1 = NSNumber(value: Float.nan)
    r.record("nanFloatNaN", both(a1, b1))
}
