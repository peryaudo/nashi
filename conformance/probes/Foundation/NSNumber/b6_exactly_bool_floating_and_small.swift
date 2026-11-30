// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b6_exactly_bool_floating_and_small(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let n0 = NSNumber(value: Double(1.0))
    r.record("double1", [show(Bool(exactly: n0)), show(n0 as? Bool)])
    let n1 = NSNumber(value: Double(0.0))
    r.record("double0", [show(Bool(exactly: n1)), show(n1 as? Bool)])
    let n2 = NSNumber(value: Double(-0.0))
    r.record("doubleMinus0", [show(Bool(exactly: n2)), show(n2 as? Bool)])
    let n3 = NSNumber(value: Double(0.5))
    r.record("double0_5", [show(Bool(exactly: n3)), show(n3 as? Bool)])
    let n4 = NSNumber(value: Double.nan)
    r.record("nan", [show(Bool(exactly: n4)), show(n4 as? Bool)])
    let n5 = NSNumber(value: UInt8(1))
    r.record("uint8_1", [show(Bool(exactly: n5)), show(n5 as? Bool)])
    let n6 = NSNumber(value: Float(1.0))
    r.record("float1", [show(Bool(exactly: n6)), show(n6 as? Bool)])
}
