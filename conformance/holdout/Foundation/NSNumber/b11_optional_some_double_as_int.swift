// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b11_optional_some_double_as_int(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let o: NSNumber? = NSNumber(value: Double(4.0))
    r.record("value", show(o as? Int))
}
