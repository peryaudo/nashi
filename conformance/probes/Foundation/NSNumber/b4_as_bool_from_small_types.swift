// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b4_as_bool_from_small_types(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("uint8_1", show(NSNumber(value: UInt8(1)) as? Bool))
    r.record("float1", show(NSNumber(value: Float(1.0)) as? Bool))
}
