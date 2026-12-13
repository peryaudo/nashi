// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_copy_measurement(_ r: Recorder) {
    let unit = Unit(symbol: "pts")
    let copy = unit.copy() as? Unit
    r.record("isUnit", copy != nil)
    if let copy = copy {
        let measurement = Measurement(value: 4, unit: copy)
        r.record("unitIsCopy", measurement.unit === copy)
        r.record("unitIsOriginal", measurement.unit === unit)
    }
}
