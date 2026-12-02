// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b15_unlabelled_init_double_held_other(_ r: Recorder) {
    func check(_ key: String, _ n: NSNumber) {
        let value = Double(n)
        let other = Double(truncating: n)
        r.record(key, String(value))
        r.record(key + "SameAsTruncating", value.bitPattern == other.bitPattern)
    }
    check("doubleMinus2_25", NSNumber(value: Double(-2.25)))
    check("int16_300", NSNumber(value: Int16(300)))
    check("float0_5", NSNumber(value: Float(0.5)))
}
