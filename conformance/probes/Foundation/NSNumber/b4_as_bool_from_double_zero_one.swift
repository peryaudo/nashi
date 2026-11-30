// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b4_as_bool_from_double_zero_one(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("double1", show(NSNumber(value: Double(1.0)) as? Bool))
    r.record("double0", show(NSNumber(value: Double(0.0)) as? Bool))
    r.record("doubleMinus0", show(NSNumber(value: Double(-0.0)) as? Bool))
}
