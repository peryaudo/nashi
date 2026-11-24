// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_subtract_dimension_same_unit(_ r: Recorder) {
    let difference = Measurement(value: 5, unit: UnitLength.kilometers) - Measurement(value: 1.5, unit: UnitLength.kilometers)
    r.record("value", difference.value)
    r.record("symbol", difference.unit.symbol)
}
