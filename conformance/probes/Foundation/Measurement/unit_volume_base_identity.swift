// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_volume_base_identity(_ r: Recorder) {
    let unit = UnitVolume.liters
    r.record("same_instance", unit === UnitVolume.baseUnit())
}
