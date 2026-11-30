// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b3_as_double_from_nan(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("doubleNaN", show(NSNumber(value: Double.nan) as? Double))
    r.record("floatNaN", show(NSNumber(value: Float.nan) as? Double))
}
