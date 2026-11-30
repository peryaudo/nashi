// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b2_as_int_from_double_huge(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("double1e30", show(NSNumber(value: Double(1e30)) as? Int))
}
