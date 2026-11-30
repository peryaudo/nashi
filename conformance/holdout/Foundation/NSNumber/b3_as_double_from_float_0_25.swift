// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b3_as_double_from_float_0_25(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("float0_25", show(NSNumber(value: Float(0.25)) as? Double))
}
