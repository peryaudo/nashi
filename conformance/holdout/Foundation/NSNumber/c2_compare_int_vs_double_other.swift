// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c2_compare_int_vs_double_other(_ r: Recorder) {
    func cmp(_ a: NSNumber, _ b: NSNumber) -> String {
        switch a.compare(b) {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    func both(_ a: NSNumber, _ b: NSNumber) -> [String] { [cmp(a, b), cmp(b, a)] }
    let a0 = NSNumber(value: Int(3))
    let b0 = NSNumber(value: Double(2.75))
    r.record("int3_double2_75", both(a0, b0))
    let a1 = NSNumber(value: Int(-2))
    let b1 = NSNumber(value: Double(-2.0))
    r.record("intMinus2_doubleMinus2", both(a1, b1))
}
