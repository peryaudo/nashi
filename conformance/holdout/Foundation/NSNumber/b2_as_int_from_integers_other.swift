// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b2_as_int_from_integers_other(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("uint32_7", show(NSNumber(value: UInt32(7)) as? Int))
    r.record("int16Minus9", show(NSNumber(value: Int16(-9)) as? Int))
}
