// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b6_exactly_double_integers(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let n0 = NSNumber(value: Double(1.5))
    r.record("double1_5", [show(Double(exactly: n0)), show(n0 as? Double)])
    let n1 = NSNumber(value: Int(42))
    r.record("int42", [show(Double(exactly: n1)), show(n1 as? Double)])
    let n2 = NSNumber(value: Int64(9_007_199_254_740_993))
    r.record("twoPow53Plus1", [show(Double(exactly: n2)), show(n2 as? Double)])
    let n3 = NSNumber(value: Int64(9_007_199_254_740_992))
    r.record("twoPow53", [show(Double(exactly: n3)), show(n3 as? Double)])
    let n4 = NSNumber(value: UInt64.max)
    r.record("uint64Max", [show(Double(exactly: n4)), show(n4 as? Double)])
    let n5 = NSNumber(value: UInt64(1) << 63)
    r.record("uint64TwoPow63", [show(Double(exactly: n5)), show(n5 as? Double)])
    let n6 = NSNumber(value: Int64.min)
    r.record("int64Min", [show(Double(exactly: n6)), show(n6 as? Double)])
}
