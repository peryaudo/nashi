// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_dimension_base_unit_identity(_ r: Recorder) {
    r.record("length", UnitLength.baseUnit() === UnitLength.meters)
    r.record("mass", UnitMass.baseUnit() === UnitMass.kilograms)
    r.record("duration", UnitDuration.baseUnit() === UnitDuration.seconds)
    r.record("temperature", UnitTemperature.baseUnit() === UnitTemperature.kelvin)
}
