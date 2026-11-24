// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_add_dimension_mixed_nonbase(_ r: Recorder) {
    let sum = Measurement(value: 1, unit: UnitLength.kilometers) + Measurement(value: 250, unit: UnitLength.centimeters)
    r.record("value", sum.value)
    r.record("symbol", sum.unit.symbol)
}
