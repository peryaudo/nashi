// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c9_isEqual_to_int_vs_double_lossy(_ r: Recorder) {
    let a0 = NSNumber(value: Int64(9_007_199_254_740_993))
    let b0 = NSNumber(value: Double(9_007_199_254_740_992))
    r.record("int64TwoPow53Plus1_doubleTwoPow53", [a0.isEqual(to: b0), b0.isEqual(to: a0)])
    let a1 = NSNumber(value: Int64.max)
    let b1 = NSNumber(value: Double(Int64.max))
    r.record("int64Max_doubleTwoPow63", [a1.isEqual(to: b1), b1.isEqual(to: a1)])
    let a2 = NSNumber(value: UInt64.max)
    let b2 = NSNumber(value: Double(UInt64.max))
    r.record("uint64Max_doubleTwoPow64", [a2.isEqual(to: b2), b2.isEqual(to: a2)])
}
