// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b6_exactly_int_bools(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let n0 = NSNumber(value: true)
    r.record("true", [show(Int(exactly: n0)), show(n0 as? Int)])
    let n1 = NSNumber(value: false)
    r.record("false", [show(Int(exactly: n1)), show(n1 as? Int)])
}
