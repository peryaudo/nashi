// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_dimension_base_unit_repeated(_ r: Recorder) {
    r.record("length", UnitLength.baseUnit() === UnitLength.baseUnit())
    r.record("mass", UnitMass.baseUnit() === UnitMass.baseUnit())
    r.record("duration", UnitDuration.baseUnit() === UnitDuration.baseUnit())
    r.record("temperature", UnitTemperature.baseUnit() === UnitTemperature.baseUnit())
}
