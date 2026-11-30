// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b6_exactly_double_floating(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let n0 = NSNumber(value: Float(0.1))
    r.record("float0_1", [show(Double(exactly: n0)), show(n0 as? Double)])
    let n1 = NSNumber(value: Double.infinity)
    r.record("infinity", [show(Double(exactly: n1)), show(n1 as? Double)])
    let n2 = NSNumber(value: true)
    r.record("true", [show(Double(exactly: n2)), show(n2 as? Double)])
}
