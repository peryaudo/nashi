// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b4_as_bool_from_bools(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("true", show(NSNumber(value: true) as? Bool))
    r.record("false", show(NSNumber(value: false) as? Bool))
}
