// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b6_exactly_int_integers_other(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let n0 = NSNumber(value: UInt16(9))
    r.record("uint16_9", [show(Int(exactly: n0)), show(n0 as? Int)])
    let n1 = NSNumber(value: Int64.min)
    r.record("int64Min", [show(Int(exactly: n1)), show(n1 as? Int)])
}
