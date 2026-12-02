// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b15_unlabelled_init_double_held(_ r: Recorder) {
    func check(_ key: String, _ n: NSNumber) {
        let value = Double(n)
        let other = Double(truncating: n)
        r.record(key, String(value))
        r.record(key + "SameAsTruncating", value.bitPattern == other.bitPattern)
    }
    check("double1_5", NSNumber(value: Double(1.5)))
    check("int42", NSNumber(value: Int(42)))
    check("float2_5", NSNumber(value: Float(2.5)))
}
