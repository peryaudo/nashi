// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b13_truncating_double_edges_other(_ r: Recorder) {
    func check(_ key: String, _ n: NSNumber) {
        let value = Double(truncating: n)
        let other = n.doubleValue
        r.record(key, String(value))
        r.record(key + "SameAsAccessor", value.bitPattern == other.bitPattern)
    }
    check("int64Max", NSNumber(value: Int64.max))
    check("uint64TwoPow63Plus1", NSNumber(value: UInt64(9_223_372_036_854_775_809)))
    check("float0_3", NSNumber(value: Float(0.3)))
}
