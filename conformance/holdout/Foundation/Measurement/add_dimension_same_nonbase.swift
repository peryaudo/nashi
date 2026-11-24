// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_add_dimension_same_nonbase(_ r: Recorder) {
    let sum = Measurement(value: 30, unit: UnitDuration.minutes) + Measurement(value: 45, unit: UnitDuration.minutes)
    r.record("value", sum.value)
    r.record("symbol", sum.unit.symbol)
}
