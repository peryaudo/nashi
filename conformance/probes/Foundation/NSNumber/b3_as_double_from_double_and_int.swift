// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b3_as_double_from_double_and_int(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("double1_5", show(NSNumber(value: Double(1.5)) as? Double))
    r.record("int42", show(NSNumber(value: Int(42)) as? Double))
}
