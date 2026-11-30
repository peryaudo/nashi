// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b6_exactly_bool_bools_and_integers(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let n0 = NSNumber(value: true)
    r.record("true", [show(Bool(exactly: n0)), show(n0 as? Bool)])
    let n1 = NSNumber(value: false)
    r.record("false", [show(Bool(exactly: n1)), show(n1 as? Bool)])
    let n2 = NSNumber(value: Int(1))
    r.record("int1", [show(Bool(exactly: n2)), show(n2 as? Bool)])
    let n3 = NSNumber(value: Int(0))
    r.record("int0", [show(Bool(exactly: n3)), show(n3 as? Bool)])
    let n4 = NSNumber(value: Int(2))
    r.record("int2", [show(Bool(exactly: n4)), show(n4 as? Bool)])
    let n5 = NSNumber(value: Int(-1))
    r.record("intMinus1", [show(Bool(exactly: n5)), show(n5 as? Bool)])
}
