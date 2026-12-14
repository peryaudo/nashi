// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_energy_property_identity(_ r: Recorder) {
    let unit = UnitEnergy.joules
    r.record("same_instance", unit === UnitEnergy.joules)
}
