// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b2_as_int_from_integers(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("int42", show(NSNumber(value: Int(42)) as? Int))
    r.record("int8Minus5", show(NSNumber(value: Int8(-5)) as? Int))
    r.record("uint64_42", show(NSNumber(value: UInt64(42)) as? Int))
    r.record("uint64Max", show(NSNumber(value: UInt64.max) as? Int))
    r.record("uint64Int64Max", show(NSNumber(value: UInt64(Int64.max)) as? Int))
}
