// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b12_truncating_int_held_other(_ r: Recorder) {
    func check(_ key: String, _ n: NSNumber) {
        let value = Int(truncating: n)
        let other = n.intValue
        r.record(key, String(value))
        r.record(key + "SameAsAccessor", value == other)
    }
    check("int16Minus300", NSNumber(value: Int16(-300)))
    check("uint32_70000", NSNumber(value: UInt32(70000)))
    check("int8Min", NSNumber(value: Int8.min))
}
