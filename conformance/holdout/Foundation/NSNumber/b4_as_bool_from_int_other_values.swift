// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b4_as_bool_from_int_other_values(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("int3", show(NSNumber(value: Int(3)) as? Bool))
    r.record("intMinus2", show(NSNumber(value: Int(-2)) as? Bool))
}
