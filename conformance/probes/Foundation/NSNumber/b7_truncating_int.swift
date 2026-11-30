// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b7_truncating_int(_ r: Recorder) {
    let n0 = NSNumber(value: Int(42))
    r.record("int42", ["\(Int(truncating: n0))", "\(n0.intValue)"])
    let n1 = NSNumber(value: Double(3.99))
    r.record("double3_99", ["\(Int(truncating: n1))", "\(n1.intValue)"])
    let n2 = NSNumber(value: Double(-3.99))
    r.record("doubleMinus3_99", ["\(Int(truncating: n2))", "\(n2.intValue)"])
    let n3 = NSNumber(value: UInt64.max)
    r.record("uint64Max", ["\(Int(truncating: n3))", "\(n3.intValue)"])
    let n4 = NSNumber(value: Double(1e30))
    r.record("double1e30", ["\(Int(truncating: n4))", "\(n4.intValue)"])
    let n5 = NSNumber(value: Double(0.5))
    r.record("double0_5", ["\(Int(truncating: n5))", "\(n5.intValue)"])
    let n6 = NSNumber(value: Int(256))
    r.record("int256", ["\(Int(truncating: n6))", "\(n6.intValue)"])
    let n7 = NSNumber(value: Float(0.1))
    r.record("float0_1", ["\(Int(truncating: n7))", "\(n7.intValue)"])
    let n8 = NSNumber(value: true)
    r.record("true", ["\(Int(truncating: n8))", "\(n8.intValue)"])
}
