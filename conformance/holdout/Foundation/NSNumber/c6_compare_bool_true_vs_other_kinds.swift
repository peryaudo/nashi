// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c6_compare_bool_true_vs_other_kinds(_ r: Recorder) {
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
    let b0 = NSNumber(value: Int8(1))
    r.record("trueInt8One", both(a0, b0))
    let a1 = NSNumber(value: true)
    let b1 = NSNumber(value: UInt64(3))
    r.record("trueUInt64Three", both(a1, b1))
}
