// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b6_exactly_double_nan(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let n0 = NSNumber(value: Double.nan)
    r.record("doubleNaN", [show(Double(exactly: n0)), show(n0 as? Double)])
    let n1 = NSNumber(value: Float.nan)
    r.record("floatNaN", [show(Double(exactly: n1)), show(n1 as? Double)])
}
