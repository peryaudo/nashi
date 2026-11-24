// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_not_equal_operator(_ r: Recorder) {
    let kilometers = Measurement(value: 2, unit: UnitLength.kilometers)
    let meters = Measurement(value: 2000, unit: UnitLength.meters)
    let other = Measurement(value: 2, unit: UnitLength.meters)
    r.record("equalAmounts", kilometers != meters)
    r.record("differentAmounts", kilometers != other)
}
