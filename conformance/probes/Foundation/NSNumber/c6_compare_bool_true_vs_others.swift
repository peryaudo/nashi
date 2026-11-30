// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c6_compare_bool_true_vs_others(_ r: Recorder) {
    func cmp(_ a: NSNumber, _ b: NSNumber) -> String {
        switch a.compare(b) {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    func both(_ a: NSNumber, _ b: NSNumber) -> [String] { [cmp(a, b), cmp(b, a)] }
    let a0 = NSNumber(value: true)
    let b0 = NSNumber(value: Int(1))
    r.record("trueInt1", both(a0, b0))
    let a1 = NSNumber(value: true)
    let b1 = NSNumber(value: Int(2))
    r.record("trueInt2", both(a1, b1))
    let a2 = NSNumber(value: true)
    let b2 = NSNumber(value: Double(1.0))
    r.record("trueDouble1", both(a2, b2))
    let a3 = NSNumber(value: true)
    let b3 = NSNumber(value: Double(0.5))
    r.record("trueDouble0_5", both(a3, b3))
}
