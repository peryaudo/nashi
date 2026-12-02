// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b13_truncating_bool_edges(_ r: Recorder) {
    func check(_ key: String, _ n: NSNumber) {
        let value = Bool(truncating: n)
        let other = n.boolValue
        r.record(key, String(value))
        r.record(key + "SameAsAccessor", value == other)
    }
    check("double0_5", NSNumber(value: Double(0.5)))
    check("int256", NSNumber(value: Int(256)))
    check("int64TwoPow32", NSNumber(value: Int64(1) << 32))
    check("doubleMinusZero", NSNumber(value: Double(-0.0)))
    check("doubleNaN", NSNumber(value: Double.nan))
}
