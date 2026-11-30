// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b10_round_trip_double_to_int(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    let x: Double = 1.0
    r.record("value", show((x as NSNumber) as? Int))
}
