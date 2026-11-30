// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b6_exactly_int_floating(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let n0 = NSNumber(value: Double(42.0))
    r.record("double42", [show(Int(exactly: n0)), show(n0 as? Int)])
    let n1 = NSNumber(value: Double(-0.0))
    r.record("doubleMinus0", [show(Int(exactly: n1)), show(n1 as? Int)])
    let n2 = NSNumber(value: Float(3.0))
    r.record("float3", [show(Int(exactly: n2)), show(n2 as? Int)])
    let n3 = NSNumber(value: Double(42.5))
    r.record("double42_5", [show(Int(exactly: n3)), show(n3 as? Int)])
    let n4 = NSNumber(value: Double(1e30))
    r.record("double1e30", [show(Int(exactly: n4)), show(n4 as? Int)])
    let n5 = NSNumber(value: Double.nan)
    r.record("nan", [show(Int(exactly: n5)), show(n5 as? Int)])
    let n6 = NSNumber(value: Double.infinity)
    r.record("infinity", [show(Int(exactly: n6)), show(n6 as? Int)])
}
