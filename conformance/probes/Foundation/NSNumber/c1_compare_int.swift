// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c1_compare_int(_ r: Recorder) {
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
    let b0 = NSNumber(value: Int(2))
    r.record("1_2", both(a0, b0))
    let a1 = NSNumber(value: Int(2))
    let b1 = NSNumber(value: Int(2))
    r.record("2_2", both(a1, b1))
    let a2 = NSNumber(value: Int(-1))
    let b2 = NSNumber(value: Int(1))
    r.record("minus1_1", both(a2, b2))
}
