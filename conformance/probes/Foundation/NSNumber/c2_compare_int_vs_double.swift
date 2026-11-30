// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c2_compare_int_vs_double(_ r: Recorder) {
    func cmp(_ a: NSNumber, _ b: NSNumber) -> String {
        switch a.compare(b) {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    func both(_ a: NSNumber, _ b: NSNumber) -> [String] { [cmp(a, b), cmp(b, a)] }
    let a0 = NSNumber(value: Int(1))
    let b0 = NSNumber(value: Double(1.5))
    r.record("int1_double1_5", both(a0, b0))
    let a1 = NSNumber(value: Int(2))
    let b1 = NSNumber(value: Double(1.5))
    r.record("int2_double1_5", both(a1, b1))
    let a2 = NSNumber(value: Int(1))
    let b2 = NSNumber(value: Double(1.0))
    r.record("int1_double1", both(a2, b2))
    let a3 = NSNumber(value: Int(-1))
    let b3 = NSNumber(value: Double(-0.5))
    r.record("intMinus1_doubleMinus0_5", both(a3, b3))
}
