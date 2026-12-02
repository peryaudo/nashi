// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b16_unlabelled_init_int_edges(_ r: Recorder) {
    func check(_ key: String, _ n: NSNumber) {
        let value = Int(n)
        let other = Int(truncating: n)
        r.record(key, String(value))
        r.record(key + "SameAsTruncating", value == other)
    }
    check("uint64Max", NSNumber(value: UInt64.max))
    check("double1e30", NSNumber(value: Double(1e30)))
    check("doubleMinus3_99", NSNumber(value: Double(-3.99)))
    check("doubleNaN", NSNumber(value: Double.nan))
}
