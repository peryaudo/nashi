// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_subtract_dimension_mixed(_ r: Recorder) {
    let difference = Measurement(value: 5, unit: UnitLength.kilometers) - Measurement(value: 300, unit: UnitLength.meters)
    r.record("value", difference.value)
    r.record("symbol", difference.unit.symbol)
}
