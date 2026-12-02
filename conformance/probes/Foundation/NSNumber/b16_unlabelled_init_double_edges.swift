// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b16_unlabelled_init_double_edges(_ r: Recorder) {
    func check(_ key: String, _ n: NSNumber) {
        let value = Double(n)
        let other = Double(truncating: n)
        r.record(key, String(value))
        r.record(key + "SameAsTruncating", value.bitPattern == other.bitPattern)
    }
    check("int64TwoPow53Plus1", NSNumber(value: Int64(9_007_199_254_740_993)))
    check("uint64Max", NSNumber(value: UInt64.max))
    check("int64Min", NSNumber(value: Int64.min))
    check("float0_1", NSNumber(value: Float(0.1)))
}
