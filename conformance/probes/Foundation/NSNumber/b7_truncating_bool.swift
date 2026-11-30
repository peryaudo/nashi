// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b7_truncating_bool(_ r: Recorder) {
    let n0 = NSNumber(value: Int(42))
    r.record("int42", ["\(Bool(truncating: n0))", "\(n0.boolValue)"])
    let n1 = NSNumber(value: Double(3.99))
    r.record("double3_99", ["\(Bool(truncating: n1))", "\(n1.boolValue)"])
    let n2 = NSNumber(value: Double(-3.99))
    r.record("doubleMinus3_99", ["\(Bool(truncating: n2))", "\(n2.boolValue)"])
    let n3 = NSNumber(value: UInt64.max)
    r.record("uint64Max", ["\(Bool(truncating: n3))", "\(n3.boolValue)"])
    let n4 = NSNumber(value: Double(1e30))
    r.record("double1e30", ["\(Bool(truncating: n4))", "\(n4.boolValue)"])
    let n5 = NSNumber(value: Double(0.5))
    r.record("double0_5", ["\(Bool(truncating: n5))", "\(n5.boolValue)"])
    let n6 = NSNumber(value: Int(256))
    r.record("int256", ["\(Bool(truncating: n6))", "\(n6.boolValue)"])
    let n7 = NSNumber(value: Float(0.1))
    r.record("float0_1", ["\(Bool(truncating: n7))", "\(n7.boolValue)"])
    let n8 = NSNumber(value: true)
    r.record("true", ["\(Bool(truncating: n8))", "\(n8.boolValue)"])
}
