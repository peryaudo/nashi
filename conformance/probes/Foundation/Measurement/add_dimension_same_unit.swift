// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_add_dimension_same_unit(_ r: Recorder) {
    let sum = Measurement(value: 1.5, unit: UnitLength.kilometers) + Measurement(value: 2, unit: UnitLength.kilometers)
    r.record("value", sum.value)
    r.record("symbol", sum.unit.symbol)
}
