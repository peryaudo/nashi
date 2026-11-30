// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b4_as_bool_from_int_other(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("int2", show(NSNumber(value: Int(2)) as? Bool))
    r.record("intMinus1", show(NSNumber(value: Int(-1)) as? Bool))
}
