// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_speed_property_identity(_ r: Recorder) {
    let unit = UnitSpeed.metersPerSecond
    r.record("same_instance", unit === UnitSpeed.metersPerSecond)
}
