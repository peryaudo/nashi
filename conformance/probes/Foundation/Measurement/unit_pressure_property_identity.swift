// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_pressure_property_identity(_ r: Recorder) {
    let unit = UnitPressure.newtonsPerMetersSquared
    r.record("same_instance", unit === UnitPressure.newtonsPerMetersSquared)
}
