// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_hash_equal_same_unit(_ r: Recorder) {
    let first = Measurement(value: 2.5, unit: UnitLength.meters)
    let second = Measurement(value: 2.5, unit: UnitLength.meters)
    r.record("sameHash", first.hashValue == second.hashValue)
}
