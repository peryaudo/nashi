// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b3_as_double_from_uint64(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("uint64Max", show(NSNumber(value: UInt64.max) as? Double))
    r.record("uint64TwoPow63", show(NSNumber(value: UInt64(1) << 63) as? Double))
}
