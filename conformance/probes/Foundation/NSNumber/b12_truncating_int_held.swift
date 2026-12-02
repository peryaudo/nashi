// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b12_truncating_int_held(_ r: Recorder) {
    func check(_ key: String, _ n: NSNumber) {
        let value = Int(truncating: n)
        let other = n.intValue
        r.record(key, String(value))
        r.record(key + "SameAsAccessor", value == other)
    }
    check("int42", NSNumber(value: Int(42)))
    check("int64Minus7", NSNumber(value: Int64(-7)))
    check("uint8_200", NSNumber(value: UInt8(200)))
}
