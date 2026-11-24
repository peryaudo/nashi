// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_hash_equal_mixed_units(_ r: Recorder) {
    let kilometers = Measurement(value: 1, unit: UnitLength.kilometers)
    let meters = Measurement(value: 1000, unit: UnitLength.meters)
    r.record("equal", kilometers == meters)
    r.record("sameHash", kilometers.hashValue == meters.hashValue)
}
