// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_power_property_identity(_ r: Recorder) {
    let unit = UnitPower.watts
    r.record("same_instance", unit === UnitPower.watts)
}
