// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_mixed_inexact(_ r: Recorder) {
    let kilometers = Measurement(value: 1, unit: UnitLength.kilometers)
    let nearly = Measurement(value: 1000.000001, unit: UnitLength.meters)
    let third = Measurement(value: 0.1, unit: UnitLength.kilometers)
    let hundred = Measurement(value: 100, unit: UnitLength.meters)
    let centimeters = Measurement(value: 30, unit: UnitLength.centimeters)
    let fraction = Measurement(value: 0.3, unit: UnitLength.meters)
    r.record("nearly", kilometers == nearly)
    r.record("tenthOfKilometer", third == hundred)
    r.record("thirtyCentimeters", centimeters == fraction)
}
