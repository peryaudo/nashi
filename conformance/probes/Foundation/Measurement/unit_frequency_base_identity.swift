// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_frequency_base_identity(_ r: Recorder) {
    let unit = UnitFrequency.hertz
    r.record("same_instance", unit === UnitFrequency.baseUnit())
}
