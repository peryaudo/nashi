// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b2_as_int_from_double_integral(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("double42", show(NSNumber(value: Double(42.0)) as? Int))
    r.record("doubleMinus0", show(NSNumber(value: Double(-0.0)) as? Int))
    r.record("float3", show(NSNumber(value: Float(3.0)) as? Int))
}
