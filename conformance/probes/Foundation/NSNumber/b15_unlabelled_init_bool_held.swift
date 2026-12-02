// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b15_unlabelled_init_bool_held(_ r: Recorder) {
    func check(_ key: String, _ n: NSNumber) {
        let value = Bool(n)
        let other = Bool(truncating: n)
        r.record(key, String(value))
        r.record(key + "SameAsTruncating", value == other)
    }
    check("true", NSNumber(value: true))
    check("false", NSNumber(value: false))
    check("int1", NSNumber(value: Int(1)))
    check("int0", NSNumber(value: Int(0)))
}
