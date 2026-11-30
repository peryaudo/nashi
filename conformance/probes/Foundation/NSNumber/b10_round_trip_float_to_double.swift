// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b10_round_trip_float_to_double(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let x: Float = 2.5
    r.record("value", show((x as NSNumber) as? Double))
}
