// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b12_truncating_bool_held(_ r: Recorder) {
    func check(_ key: String, _ n: NSNumber) {
        let value = Bool(truncating: n)
        let other = n.boolValue
        r.record(key, String(value))
        r.record(key + "SameAsAccessor", value == other)
    }
    check("true", NSNumber(value: true))
    check("false", NSNumber(value: false))
    check("int1", NSNumber(value: Int(1)))
    check("int0", NSNumber(value: Int(0)))
}
