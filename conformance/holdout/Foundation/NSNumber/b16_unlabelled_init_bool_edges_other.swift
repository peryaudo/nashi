// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b16_unlabelled_init_bool_edges_other(_ r: Recorder) {
    func check(_ key: String, _ n: NSNumber) {
        let value = Bool(n)
        let other = Bool(truncating: n)
        r.record(key, String(value))
        r.record(key + "SameAsTruncating", value == other)
    }
    check("doubleMinus0_25", NSNumber(value: Double(-0.25)))
    check("int512", NSNumber(value: Int(512)))
    check("int64TwoPow40", NSNumber(value: Int64(1) << 40))
}
