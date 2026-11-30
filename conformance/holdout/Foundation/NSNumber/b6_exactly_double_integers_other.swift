// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b6_exactly_double_integers_other(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let n0 = NSNumber(value: Int64(9_007_199_254_740_994))
    r.record("twoPow53Plus2", [show(Double(exactly: n0)), show(n0 as? Double)])
    let n1 = NSNumber(value: (UInt64(1) << 63) + 1)
    r.record("uint64TwoPow63Plus1", [show(Double(exactly: n1)), show(n1 as? Double)])
}
