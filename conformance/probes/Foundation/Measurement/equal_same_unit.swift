// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_same_unit(_ r: Recorder) {
    let first = Measurement(value: 2.5, unit: UnitLength.meters)
    let second = Measurement(value: 2.5, unit: UnitLength.meters)
    let third = Measurement(value: 2.6, unit: UnitLength.meters)
    r.record("equal", first == second)
    r.record("different", first == third)
}
