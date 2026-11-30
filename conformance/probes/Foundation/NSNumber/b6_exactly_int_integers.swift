// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b6_exactly_int_integers(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let n0 = NSNumber(value: Int(42))
    r.record("int42", [show(Int(exactly: n0)), show(n0 as? Int)])
    let n1 = NSNumber(value: Int8(-5))
    r.record("int8Minus5", [show(Int(exactly: n1)), show(n1 as? Int)])
    let n2 = NSNumber(value: UInt64(42))
    r.record("uint64_42", [show(Int(exactly: n2)), show(n2 as? Int)])
    let n3 = NSNumber(value: UInt64.max)
    r.record("uint64Max", [show(Int(exactly: n3)), show(n3 as? Int)])
    let n4 = NSNumber(value: UInt64(Int64.max))
    r.record("uint64Int64Max", [show(Int(exactly: n4)), show(n4 as? Int)])
}
