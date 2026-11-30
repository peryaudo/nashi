// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c6_compare_bool_false_vs_others(_ r: Recorder) {
    func cmp(_ a: NSNumber, _ b: NSNumber) -> String {
        switch a.compare(b) {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    func both(_ a: NSNumber, _ b: NSNumber) -> [String] { [cmp(a, b), cmp(b, a)] }
    let a0 = NSNumber(value: false)
    let b0 = NSNumber(value: Int(0))
    r.record("falseInt0", both(a0, b0))
    let a1 = NSNumber(value: false)
    let b1 = NSNumber(value: Double(-0.0))
    r.record("falseDoubleMinus0", both(a1, b1))
}
