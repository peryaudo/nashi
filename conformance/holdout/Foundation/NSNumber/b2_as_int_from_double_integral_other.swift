// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b2_as_int_from_double_integral_other(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("doubleMinus8", show(NSNumber(value: Double(-8.0)) as? Int))
}
