// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_area_property_identity(_ r: Recorder) {
    let unit = UnitArea.squareMeters
    r.record("same_instance", unit === UnitArea.squareMeters)
}
