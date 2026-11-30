// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b7_truncating_double(_ r: Recorder) {
    let n0 = NSNumber(value: Int(42))
    r.record("int42", ["\(Double(truncating: n0))", "\(n0.doubleValue)"])
    let n1 = NSNumber(value: Double(3.99))
    r.record("double3_99", ["\(Double(truncating: n1))", "\(n1.doubleValue)"])
    let n2 = NSNumber(value: Double(-3.99))
    r.record("doubleMinus3_99", ["\(Double(truncating: n2))", "\(n2.doubleValue)"])
    let n3 = NSNumber(value: UInt64.max)
    r.record("uint64Max", ["\(Double(truncating: n3))", "\(n3.doubleValue)"])
    let n4 = NSNumber(value: Double(1e30))
    r.record("double1e30", ["\(Double(truncating: n4))", "\(n4.doubleValue)"])
    let n5 = NSNumber(value: Double(0.5))
    r.record("double0_5", ["\(Double(truncating: n5))", "\(n5.doubleValue)"])
    let n6 = NSNumber(value: Int(256))
    r.record("int256", ["\(Double(truncating: n6))", "\(n6.doubleValue)"])
    let n7 = NSNumber(value: Float(0.1))
    r.record("float0_1", ["\(Double(truncating: n7))", "\(n7.doubleValue)"])
    let n8 = NSNumber(value: true)
    r.record("true", ["\(Double(truncating: n8))", "\(n8.doubleValue)"])
}
