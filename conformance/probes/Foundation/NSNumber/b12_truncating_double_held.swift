// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b12_truncating_double_held(_ r: Recorder) {
    func check(_ key: String, _ n: NSNumber) {
        let value = Double(truncating: n)
        let other = n.doubleValue
        r.record(key, String(value))
        r.record(key + "SameAsAccessor", value.bitPattern == other.bitPattern)
    }
    check("double1_5", NSNumber(value: Double(1.5)))
    check("int42", NSNumber(value: Int(42)))
    check("float2_5", NSNumber(value: Float(2.5)))
}
