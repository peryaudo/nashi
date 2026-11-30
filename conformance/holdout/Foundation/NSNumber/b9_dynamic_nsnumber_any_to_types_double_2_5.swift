// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b9_dynamic_nsnumber_any_to_types_double_2_5(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let n = NSNumber(value: Double(2.5))
    let any: Any = n
    r.record("int", show(any as? Int))
    r.record("double", show(any as? Double))
    r.record("bool", show(any as? Bool))
    r.record("string", show(any as? String))
}
