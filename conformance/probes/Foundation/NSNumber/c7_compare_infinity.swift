// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c7_compare_infinity(_ r: Recorder) {
    func cmp(_ a: NSNumber, _ b: NSNumber) -> String {
        switch a.compare(b) {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    func both(_ a: NSNumber, _ b: NSNumber) -> [String] { [cmp(a, b), cmp(b, a)] }
    let a0 = NSNumber(value: Double.infinity)
    let b0 = NSNumber(value: Double.greatestFiniteMagnitude)
    r.record("infinityGreatest", both(a0, b0))
    let a1 = NSNumber(value: Double.infinity)
    let b1 = NSNumber(value: Int64.max)
    r.record("infinityInt64Max", both(a1, b1))
    let a2 = NSNumber(value: Double.infinity)
    let b2 = NSNumber(value: Double.infinity)
    r.record("infinityInfinity", both(a2, b2))
}
