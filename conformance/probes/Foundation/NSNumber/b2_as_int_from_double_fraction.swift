// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b2_as_int_from_double_fraction(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("double42_5", show(NSNumber(value: Double(42.5)) as? Int))
}
