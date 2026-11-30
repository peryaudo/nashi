// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c1_compare_int_other(_ r: Recorder) {
    func cmp(_ a: NSNumber, _ b: NSNumber) -> String {
        switch a.compare(b) {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    func both(_ a: NSNumber, _ b: NSNumber) -> [String] { [cmp(a, b), cmp(b, a)] }
    let a0 = NSNumber(value: Int(5))
    let b0 = NSNumber(value: Int(3))
    r.record("5_3", both(a0, b0))
    let a1 = NSNumber(value: Int(0))
    let b1 = NSNumber(value: Int(0))
    r.record("0_0", both(a1, b1))
}
