// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b4_as_bool_from_double_other(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("double0_5", show(NSNumber(value: Double(0.5)) as? Bool))
    r.record("nan", show(NSNumber(value: Double.nan) as? Bool))
}
