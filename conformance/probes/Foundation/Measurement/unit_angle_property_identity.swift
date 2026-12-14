// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_angle_property_identity(_ r: Recorder) {
    let unit = UnitAngle.degrees
    r.record("same_instance", unit === UnitAngle.degrees)
}
