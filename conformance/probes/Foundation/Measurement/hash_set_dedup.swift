// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_hash_set_dedup(_ r: Recorder) {
    let lengths: Set = [
        Measurement(value: 1, unit: UnitLength.kilometers),
        Measurement(value: 1000, unit: UnitLength.meters),
        Measurement(value: 1, unit: UnitLength.kilometers),
        Measurement(value: 2, unit: UnitLength.meters),
    ]
    r.record("count", lengths.count)
    r.record("containsCentimeters", lengths.contains(Measurement(value: 200, unit: UnitLength.centimeters)))
}
