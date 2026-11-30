// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b2_as_int_from_nonfinite(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("nan", show(NSNumber(value: Double.nan) as? Int))
    r.record("infinity", show(NSNumber(value: Double.infinity) as? Int))
}
