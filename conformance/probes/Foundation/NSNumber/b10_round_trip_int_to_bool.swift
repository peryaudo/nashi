// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b10_round_trip_int_to_bool(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let x: Int = 1
    r.record("value", show((x as NSNumber) as? Bool))
}
